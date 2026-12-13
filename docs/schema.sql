-- DC Smart reference schema v1 (SQLite 3 with FTS5). Translate to Drift migrations.
PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE gazette_documents (
 id TEXT PRIMARY KEY, sha256 TEXT NOT NULL UNIQUE CHECK(length(sha256)=64), filename TEXT NOT NULL,
 district TEXT NOT NULL, tehsil TEXT NOT NULL, financial_year TEXT NOT NULL, printed_date TEXT, effective_date TEXT,
 page_count INTEGER NOT NULL CHECK(page_count>0), byte_length INTEGER NOT NULL CHECK(byte_length>0),
 state TEXT NOT NULL CHECK(state IN ('staging','text_only','approved','archived','rejected')),
 imported_at_utc TEXT NOT NULL, approved_at_utc TEXT, parser_version TEXT NOT NULL
);
CREATE TABLE pages (document_id TEXT NOT NULL REFERENCES gazette_documents(id) ON DELETE RESTRICT, page_no INTEGER NOT NULL CHECK(page_no>0), page_text TEXT NOT NULL, PRIMARY KEY(document_id,page_no));
CREATE TABLE rates (
 id INTEGER PRIMARY KEY, document_id TEXT NOT NULL REFERENCES gazette_documents(id) ON DELETE RESTRICT,
 serial INTEGER NOT NULL CHECK(serial>0), page_no INTEGER NOT NULL, tehsil TEXT NOT NULL, town TEXT NOT NULL,
 revenue_circle TEXT NOT NULL, property_area TEXT NOT NULL, classification TEXT NOT NULL, location TEXT NOT NULL,
 square_no TEXT NOT NULL DEFAULT '', killa_no TEXT NOT NULL DEFAULT '', khasra_no TEXT NOT NULL DEFAULT '',
 dc_rate_raw TEXT NOT NULL, dc_rate_pkr INTEGER NOT NULL CHECK(dc_rate_pkr>=0), unit TEXT NOT NULL CHECK(unit IN ('Marla','Sarsahi','Kanal','Acre')),
 structure_rate_raw TEXT NOT NULL, structure_rate_pkr INTEGER NOT NULL CHECK(structure_rate_pkr>=0),
 conversion_tag INTEGER NOT NULL CHECK(conversion_tag IN (0,1)), search_text TEXT NOT NULL, chak_code TEXT NOT NULL DEFAULT '',
 UNIQUE(document_id,serial), FOREIGN KEY(document_id,page_no) REFERENCES pages(document_id,page_no) ON DELETE RESTRICT
);
CREATE INDEX rates_facets ON rates(document_id,town,revenue_circle,classification,location,unit);
CREATE INDEX rates_conversion ON rates(document_id,conversion_tag);
CREATE INDEX rates_page ON rates(document_id,page_no);
CREATE VIRTUAL TABLE rates_fts USING fts5(search_text, content='rates', content_rowid='id', prefix='1 2 3');
CREATE TRIGGER rates_ai AFTER INSERT ON rates BEGIN INSERT INTO rates_fts(rowid,search_text) VALUES(new.id,new.search_text); END;
CREATE TRIGGER rates_ad AFTER DELETE ON rates BEGIN INSERT INTO rates_fts(rates_fts,rowid,search_text) VALUES('delete',old.id,old.search_text); END;
CREATE TRIGGER rates_au AFTER UPDATE ON rates BEGIN INSERT INTO rates_fts(rates_fts,rowid,search_text) VALUES('delete',old.id,old.search_text); INSERT INTO rates_fts(rowid,search_text) VALUES(new.id,new.search_text); END;
CREATE TABLE favourites (document_id TEXT NOT NULL, serial INTEGER NOT NULL, saved_at_utc TEXT NOT NULL, PRIMARY KEY(document_id,serial), FOREIGN KEY(document_id,serial) REFERENCES rates(document_id,serial) ON DELETE RESTRICT);
CREATE TABLE recent (document_id TEXT NOT NULL, serial INTEGER NOT NULL, viewed_at_utc TEXT NOT NULL, PRIMARY KEY(document_id,serial), FOREIGN KEY(document_id,serial) REFERENCES rates(document_id,serial) ON DELETE RESTRICT);
CREATE TABLE bills (
 id TEXT PRIMARY KEY, document_id TEXT NOT NULL, serial INTEGER NOT NULL, created_at_utc TEXT NOT NULL,
 session_id TEXT NOT NULL, input_fingerprint TEXT NOT NULL, snapshot_json TEXT NOT NULL, case_ref TEXT NOT NULL DEFAULT '',
 quantity_decimal TEXT NOT NULL, pct_decimal TEXT, rule_ref TEXT NOT NULL DEFAULT '', land_paisa INTEGER NOT NULL CHECK(land_paisa>=0), fee_paisa INTEGER CHECK(fee_paisa>=0),
 previous_bill_id TEXT REFERENCES bills(id) ON DELETE SET NULL,
 CHECK((pct_decimal IS NULL AND fee_paisa IS NULL) OR (pct_decimal IS NOT NULL AND fee_paisa IS NOT NULL AND length(trim(rule_ref))>0)),
 UNIQUE(session_id,input_fingerprint), FOREIGN KEY(document_id,serial) REFERENCES rates(document_id,serial) ON DELETE RESTRICT
);
CREATE INDEX bills_date ON bills(created_at_utc DESC);
CREATE TABLE settings (key TEXT PRIMARY KEY, value_json TEXT NOT NULL);
CREATE TABLE import_issues (id INTEGER PRIMARY KEY, document_id TEXT NOT NULL REFERENCES gazette_documents(id) ON DELETE RESTRICT, page_no INTEGER, serial INTEGER, severity TEXT NOT NULL CHECK(severity IN ('info','warning','error')), code TEXT NOT NULL, raw_value TEXT, resolution TEXT, created_at_utc TEXT NOT NULL);
