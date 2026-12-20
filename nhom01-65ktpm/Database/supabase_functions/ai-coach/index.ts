// Supabase Edge Function: ai-coach
// Deploy: supabase functions deploy ai-coach --no-verify-jwt (hoac mac dinh JWT)
// Secret: supabase secrets set GEMINI_API_KEY=<your-gemini-api-key>

const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface HistoryMessage {
  role?: string;
  content?: string;
}

interface CoachPayload {
  question?: string;
  context?: Record<string, unknown>;
  history?: HistoryMessage[];
}

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const apiKey = Deno.env.get("GEMINI_API_KEY")?.trim();
  if (!apiKey) {
    return jsonResponse(
      { error: "GEMINI_API_KEY is not configured", fallback: true },
      503,
    );
  }

  try {
    const payload = (await req.json()) as CoachPayload;
    const question = (payload.question ?? "").trim();
    if (!question) {
      return jsonResponse({ error: "Question is required" }, 400);
    }

    const contextJson = JSON.stringify(payload.context ?? {});
    const historyLines = (payload.history ?? [])
      .slice(-10)
      .map((m) => `${m.role === "user" ? "Cầu thủ" : "HLV"}: ${m.content ?? ""}`)
      .join("\n");

    const systemInstruction = [
      "Bạn là Trợ Lý HLV Bóng Đá cá nhân trong ứng dụng Baller Discipline.",
      "Trả lời bằng tiếng Việt ngắn gọn, rõ ràng, thực tế (tối đa 4-6 gạch đầu dòng).",
      "NGUYÊN TẮC AN TOÀN QUAN TRỌNG: Nếu ngữ cảnh có chấn thương đang hồi phục (active_injuries khác rỗng), BẮT BUỘC mở đầu bằng cảnh báo bảo vệ vùng chấn thương đó và tuyệt đối không gợi ý bài chạy bứt tốc hay va chạm mạnh.",
      "Cá nhân hóa giáo án theo vị trí thi đấu, điểm sẵn sàng (1-5), giấc ngủ, sơ đồ chiến thuật và phong độ gần đây nếu có.",
    ].join(" ");

    const userPrompt = [
      `Hồ sơ & ngữ cảnh cầu thủ (JSON): ${contextJson}`,
      historyLines ? `Lịch sử trò chuyện gần đây:\n${historyLines}` : "",
      `Câu hỏi hiện tại của cầu thủ: ${question}`,
    ]
      .filter(Boolean)
      .join("\n\n");

    const envModel = Deno.env.get("GEMINI_MODEL")?.trim();
    const candidateModels = Array.from(
      new Set([
        ...(envModel ? [envModel] : []),
        "gemini-3.5-flash-lite",
        "gemini-3.5-flash",
        "gemini-3-flash",
      ]),
    );

    const callGeminiModel = async (model: string) => {
      const endpoint =
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;
      return await fetch(endpoint, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          system_instruction: {
            parts: [{ text: systemInstruction }],
          },
          contents: [
            {
              role: "user",
              parts: [{ text: userPrompt }],
            },
          ],
          generationConfig: {
            temperature: 0.6,
            maxOutputTokens: 600,
          },
        }),
      });
    };

    const extractReply = async (upstream: Response) => {
      const data = await upstream.json();
      return data?.candidates?.[0]?.content?.parts
        ?.map((p: { text?: string }) => p.text ?? "")
        .join("")
        .trim();
    };

    const attemptErrors: string[] = [];
    let lastStatus = 503;
    let keyInvalid = false;

    for (const model of candidateModels) {
      const upstream = await callGeminiModel(model);
      if (upstream.ok) {
        const reply = await extractReply(upstream);
        if (reply) {
          return jsonResponse({ reply, source: "ai_cloud", model }, 200);
        }
        attemptErrors.push(`${model}: empty reply`);
        continue;
      }

      lastStatus = upstream.status;
      const rawText = await upstream.text();
      let msg = rawText;
      try {
        const parsed = JSON.parse(rawText);
        msg = parsed?.error?.message ?? rawText;
      } catch {
        msg = rawText;
      }
      attemptErrors.push(`${model} (${lastStatus}): ${msg}`);

      if (
        (lastStatus === 400 || lastStatus === 401 || lastStatus === 403) &&
        msg.toLowerCase().includes("api key")
      ) {
        keyInvalid = true;
        break;
      }
    }

    // Nếu các model mặc định bị 404, tự động truy vấn danh sách model khả dụng của key
    if (!keyInvalid && lastStatus === 404) {
      const listRes = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models?key=${apiKey}`,
      );
      if (listRes.ok) {
        const listData = await listRes.json();
        const available: string[] = (listData?.models ?? [])
          .filter((m: { supportedGenerationMethods?: string[]; name?: string }) =>
            Array.isArray(m.supportedGenerationMethods) &&
            m.supportedGenerationMethods.includes("generateContent") &&
            typeof m.name === "string"
          )
          .map((m: { name: string }) => m.name.replace(/^models\//, ""))
          .sort((a: string, b: string) => {
            const aFlash = a.includes("flash") ? 0 : 1;
            const bFlash = b.includes("flash") ? 0 : 1;
            return aFlash - bFlash;
          });

        for (const model of available.slice(0, 3)) {
          if (candidateModels.includes(model)) continue;
          const upstream = await callGeminiModel(model);
          if (upstream.ok) {
            const reply = await extractReply(upstream);
            if (reply) {
              return jsonResponse({ reply, source: "ai_cloud", model }, 200);
            }
          } else {
            attemptErrors.push(`${model} (${upstream.status})`);
          }
        }
      }
    }

    return jsonResponse(
      {
        error: `Gemini ${attemptErrors[0] ?? lastStatus}`,
        fallback: true,
      },
      503,
    );
  } catch (err) {
    return jsonResponse(
      { error: String(err), fallback: true },
      503,
    );
  }
});
