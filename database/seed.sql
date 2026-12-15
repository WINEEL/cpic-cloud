-- Demo data for local use. All people and accounts here are fictional.
-- Passwords:  cloud / cloud123,  verifier / verifier123,  manager / manager123,
--             alice / alice123,  bob / bob123,  charlie / charlie123
-- Generate a new hash with:  java -cp webapp/WEB-INF/classes cpic.Crypto <password>
USE cpic;

INSERT INTO staff (role, username, password_hash) VALUES
  ('server',   'cloud',    'pbkdf2_sha256$210000$kprIeidbuHmNpTcoQtHecg==$9Bm22CcN6njdI8s43RZhsALfrAvCIYUdBnaihg/2fLc='),
  ('verifier', 'verifier', 'pbkdf2_sha256$210000$iOAAvjAnIqyE4jRH/95k2w==$hLJ29flSUYltbQ5cyMuC7Kyvwe3FZT6bZr08QJvyTiM='),
  ('manager',  'manager',  'pbkdf2_sha256$210000$AgcLw6ME/FRXGrRTArIpJQ==$Y6h5hU25JsxLyP4AOBp7TlpZfifb/wjKrQeqr0M2hc8=');

-- Each group gets its own random AES-256 key.
INSERT INTO user_groups (name, group_key) VALUES
  ('Software Developer', TO_BASE64(RANDOM_BYTES(32))),
  ('Auditor',            TO_BASE64(RANDOM_BYTES(32))),
  ('Civil Engineer',     TO_BASE64(RANDOM_BYTES(32)));

-- alice and bob are approved members of "Software Developer"; charlie is waiting for approval.
-- Signing keys are created automatically on approval or on the first upload.
INSERT INTO users (username, password_hash, email, mobile, dob, gender, address, location, group_id, status) VALUES
  ('alice',   'pbkdf2_sha256$210000$RSUIyR3Qs9/8NykPKx4MIw==$G2khGvyHwsvM3T7Wm92GWjL9JfG/eIwj1MLBi7RNMTI=',
   'alice@example.com',   '0000000001', '2000-01-15', 'Female', '1 Example Street', 'Demo City',
   (SELECT id FROM user_groups WHERE name = 'Software Developer'), 'Authorized'),
  ('bob',     'pbkdf2_sha256$210000$Q5AVSv8pabUizHuOV7PR+g==$kor3zRxAIzVNuponzrlbVJ/ZwNwGl0ZDSXjXqqz969s=',
   'bob@example.com',     '0000000002', '1999-07-02', 'Male',   '2 Example Street', 'Demo City',
   (SELECT id FROM user_groups WHERE name = 'Software Developer'), 'Authorized'),
  ('charlie', 'pbkdf2_sha256$210000$d3E6pkCw27fqiW9I86+FOg==$hnmwzJKvQJZcvVK/i/Hyvs78ClKmrS8HEB68VHCzu+M=',
   'charlie@example.com', '0000000003', '2001-11-20', 'Other',  '3 Example Street', 'Demo City',
   (SELECT id FROM user_groups WHERE name = 'Auditor'), 'Waiting');
