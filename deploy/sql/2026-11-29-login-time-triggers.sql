-- ============================================================================
-- 2026-11-29 Vexus 维护：注册/登录补写「最后登录时间」触发器
-- 适用库：jiaoyipan（MySQL 5.7）
-- 作用：
--   1) 新建账号时（注册/后台新增）若 LAST_LOGIN_TIME 为空，写入当前时间；
--   2) 每次登录/注册写入 T_TOKEN 时，更新对应 PAT_PARTY.LAST_LOGIN_TIME = NOW()
--      （覆盖密码登录、邮箱验证码登录、注册自动登录三条路径）；
--   3) 应用更新其它字段时，防止把 LAST_LOGIN_TIME 覆盖为 NULL。
-- 说明：不需要重启应用；触发器走数据库层，对所有 webapp 生效。
-- 回滚：DROP TRIGGER IF EXISTS trg_party_bi_login_time; 等 3 个触发器。
-- ============================================================================

DROP TRIGGER IF EXISTS trg_party_bi_login_time;
DROP TRIGGER IF EXISTS trg_token_ai_login_time;
DROP TRIGGER IF EXISTS trg_party_bu_keep_login_time;

DELIMITER $$

CREATE TRIGGER trg_party_bi_login_time BEFORE INSERT ON PAT_PARTY
FOR EACH ROW
BEGIN
  IF NEW.LAST_LOGIN_TIME IS NULL THEN
    SET NEW.LAST_LOGIN_TIME = NOW();
  END IF;
END$$

CREATE TRIGGER trg_token_ai_login_time AFTER INSERT ON T_TOKEN
FOR EACH ROW
BEGIN
  UPDATE PAT_PARTY SET LAST_LOGIN_TIME = NOW() WHERE UUID = NEW.PARTY_ID;
END$$

CREATE TRIGGER trg_party_bu_keep_login_time BEFORE UPDATE ON PAT_PARTY
FOR EACH ROW
BEGIN
  IF NEW.LAST_LOGIN_TIME IS NULL THEN
    SET NEW.LAST_LOGIN_TIME = OLD.LAST_LOGIN_TIME;
  END IF;
END$$

DELIMITER ;

-- 应用：mysql -uroot jiaoyipan < 2026-11-29-login-time-triggers.sql
