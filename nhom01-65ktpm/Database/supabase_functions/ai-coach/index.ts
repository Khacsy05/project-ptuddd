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

    const model = Deno.env.get("GEMINI_MODEL")?.trim() || "gemini-2.5-flash";
    const endpoint =
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;

    const upstream = await fetch(endpoint, {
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

    if (!upstream.ok) {
      const detail = await upstream.text();
      return jsonResponse(
        { error: "Upstream Gemini error", detail, fallback: true },
        503,
      );
    }

    const data = await upstream.json();
    const reply = data?.candidates?.[0]?.content?.parts
      ?.map((p: { text?: string }) => p.text ?? "")
      .join("")
      .trim();

    if (!reply) {
      return jsonResponse(
        { error: "Empty reply from Gemini", fallback: true },
        503,
      );
    }

    return jsonResponse({ reply, source: "ai_cloud" }, 200);
  } catch (err) {
    return jsonResponse(
      { error: String(err), fallback: true },
      503,
    );
  }
});
