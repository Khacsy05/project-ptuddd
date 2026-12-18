-- ========================================================
-- MIGRATION v2 - PHÂN HỆ 4: NHẬT KÝ TRẬN ĐẤU (Hà Văn Phong)
-- Bổ sung thông tin trận đấu, lịch sử đối đầu và thẻ tình huống.
-- Chỉ THÊM cột mới, không đổi/xóa cột cũ => Phân hệ 5 (Analytics)
-- vẫn đọc goals/assists/rating như trước.
-- Chạy 1 lần trong Supabase Dashboard > SQL Editor. Chạy lại không lỗi.
-- ========================================================

ALTER TABLE public.match_journals
    ADD COLUMN IF NOT EXISTS opponent TEXT,                -- Tên đội đối thủ
    ADD COLUMN IF NOT EXISTS score_for INT,                -- Bàn đội mình
    ADD COLUMN IF NOT EXISTS score_against INT,            -- Bàn đội đối thủ
    ADD COLUMN IF NOT EXISTS minutes_played INT,           -- Số phút thi đấu
    ADD COLUMN IF NOT EXISTS position TEXT,                -- Vị trí đá trong trận
    ADD COLUMN IF NOT EXISTS is_home BOOLEAN,              -- Sân nhà / sân khách
    ADD COLUMN IF NOT EXISTS tags TEXT[] NOT NULL DEFAULT '{}'; -- Thẻ tình huống

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'match_journals_score_check') THEN
        ALTER TABLE public.match_journals ADD CONSTRAINT match_journals_score_check
            CHECK ((score_for IS NULL OR score_for >= 0) AND (score_against IS NULL OR score_against >= 0));
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'match_journals_minutes_check') THEN
        ALTER TABLE public.match_journals ADD CONSTRAINT match_journals_minutes_check
            CHECK (minutes_played IS NULL OR (minutes_played >= 0 AND minutes_played <= 150));
    END IF;
END $$;

-- Tra cứu lịch sử đối đầu nhanh theo người dùng + đối thủ
CREATE INDEX IF NOT EXISTS idx_match_journals_user_opponent
    ON public.match_journals (user_id, lower(opponent));

-- Báo PostgREST nạp lại schema để app thấy cột mới ngay
NOTIFY pgrst, 'reload schema';
