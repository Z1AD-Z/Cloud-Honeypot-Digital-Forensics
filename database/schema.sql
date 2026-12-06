PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS evidence_files (
    id              INTEGER PRIMARY KEY,
    s3_key          TEXT NOT NULL UNIQUE,
    file_name       TEXT NOT NULL,
    evidence_type   TEXT NOT NULL CHECK (evidence_type IN
                      ('cowrie_json', 'tty_recording', 'captured_file', 'manifest')),
    expected_sha256 TEXT NOT NULL,   -- from the manifest created on EC2
    size_bytes      INTEGER,
    collected_at    TEXT NOT NULL    -- UTC, ISO 8601
);

CREATE TABLE IF NOT EXISTS verification_results (
    id              INTEGER PRIMARY KEY,
    evidence_id     INTEGER NOT NULL REFERENCES evidence_files(id),
    computed_sha256 TEXT,
    status          TEXT NOT NULL CHECK (status IN ('match', 'mismatch', 'missing')),
    verified_at     TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
    id          TEXT PRIMARY KEY,    -- Cowrie session id
    src_ip      TEXT,
    started_at  TEXT,
    ended_at    TEXT,
    evidence_id INTEGER REFERENCES evidence_files(id)
);

CREATE TABLE IF NOT EXISTS events (
    id          INTEGER PRIMARY KEY,
    session_id  TEXT REFERENCES sessions(id),
    evidence_id INTEGER REFERENCES evidence_files(id),
    event_time  TEXT NOT NULL,
    event_type  TEXT NOT NULL,       -- e.g. cowrie.login.failed
    message     TEXT,
    raw_json    TEXT
);

CREATE TABLE IF NOT EXISTS iocs (
    id         INTEGER PRIMARY KEY,
    ioc_type   TEXT NOT NULL CHECK (ioc_type IN
                 ('ip', 'url', 'domain', 'file_hash', 'username', 'password', 'command')),
    value      TEXT NOT NULL,
    session_id TEXT REFERENCES sessions(id),
    event_id   INTEGER REFERENCES events(id),
    first_seen TEXT,
    UNIQUE (ioc_type, value, session_id)
);

CREATE TABLE IF NOT EXISTS custody_log (   -- chain of custody (RFC 3227)
    id          INTEGER PRIMARY KEY,
    evidence_id INTEGER REFERENCES evidence_files(id),
    action      TEXT NOT NULL,             -- downloaded, verified, parsed, reported
    actor       TEXT NOT NULL,
    action_time TEXT NOT NULL,
    details     TEXT
);

CREATE INDEX IF NOT EXISTS idx_events_time ON events(event_time);
CREATE INDEX IF NOT EXISTS idx_events_session ON events(session_id);
CREATE INDEX IF NOT EXISTS idx_iocs_value ON iocs(value);

CREATE VIEW IF NOT EXISTS timeline AS
    SELECT event_time, session_id, event_type, message, evidence_id
    FROM events ORDER BY event_time;