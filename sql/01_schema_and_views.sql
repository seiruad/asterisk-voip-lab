-- 1. Таблица сотрудников
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    internal_phone VARCHAR(20) UNIQUE NOT NULL,
    pin_code VARCHAR(40) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

-- 2. VIEW для Asterisk (PJSIP)
CREATE VIEW ps_endpoints AS
SELECT
    internal_phone AS id,
    'transport-udp'::VARCHAR(40) AS transport,
    internal_phone AS aors,
    internal_phone AS auth,
    'internal'::VARCHAR(40) AS context,
    'all'::VARCHAR(40) AS disallow,
    'ulaw,alaw'::VARCHAR(40) AS allow,
    'no'::VARCHAR(10) AS direct_media,
    (full_name || ' <' || internal_phone || '>')::VARCHAR(120) AS callerid
FROM employees
WHERE is_active = TRUE;

CREATE VIEW ps_auths AS
SELECT
    internal_phone AS id,
    'userpass'::VARCHAR(40) AS auth_type,
    pin_code AS password,
    internal_phone AS username
FROM employees
WHERE is_active = TRUE;

CREATE VIEW ps_aors AS
SELECT
    internal_phone AS id,
    1 AS max_contacts,
    'yes'::VARCHAR(10) AS remove_existing
FROM employees
WHERE is_active = TRUE;


-- 3. Таблица истории звонков (CDR)
CREATE TABLE cdr (
    id SERIAL PRIMARY KEY,
    start TIMESTAMP,
    answer TIMESTAMP,
    "end" TIMESTAMP,
    clid VARCHAR(80),
    src VARCHAR(80),
    dst VARCHAR(80),
    dcontext VARCHAR(80),
    channel VARCHAR(80),
    dstchannel VARCHAR(80),
    lastapp VARCHAR(80),
    lastdata VARCHAR(80),
    duration INT,
    billsec INT,
    disposition VARCHAR(45),
    uniqueid VARCHAR(150)
);