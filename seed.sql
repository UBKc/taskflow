-- demo verisi: 3 kullanici, 1 board, 3 liste, 10 kart, 4 etiket (ekran goruntusu ve api testleri icin)
-- girisler (ucunun de sifresi demo1234, bcrypt ile hashli):
--   umut@taskflow.dev   / demo1234   -> board sahibi (admin)
--   elif@taskflow.dev   / demo1234   -> davetli uye (member)
--   ayse@taskflow.dev   / demo1234   -> ikinci yonetici (admin)

-- tekrar calistirilabilsin diye mevcut demo verisini siliyorum, id'ler sifirlaniyor
TRUNCATE card_labels, labels, cards, lists, board_members, boards, users
    RESTART IDENTITY CASCADE;

-- kullanicilar. sifreler bcrypt (cost 10) ile hashli, duz metin tutulmuyor, giriste bcrypt.compare ile kontrol ediliyor
INSERT INTO users (name, email, password_hash) VALUES
  -- sifre: demo1234
  ('Umut Boran', 'umut@taskflow.dev', '$2b$10$YWlxxgZKVCdMrxA2ZYVrz.93pDS/vdsBk4OJihik7pp3ERI7xWJWy'),
  -- sifre: demo1234
  ('Elif Yılmaz', 'elif@taskflow.dev', '$2b$10$GuHyhfWKXyLuu5BfIpmmzesMz.L4RFZ0bWEcWUKncfk0frNX3djei'),
  -- sifre: demo1234
  ('Ayşe Kaya', 'ayse@taskflow.dev', '$2b$10$vRD9uLUl71CgxZMWV.Q9yO2keAuWhExXr/MSU4mRMJ5MGr9AAPj6W');

-- board (sahibi umut)
INSERT INTO boards (name, owner_id) VALUES
  ('Yaz Stajı Görev Panosu', (SELECT id FROM users WHERE email = 'umut@taskflow.dev'));

-- board uyeleri ve rolleri
INSERT INTO board_members (board_id, user_id, role) VALUES
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'),
   (SELECT id FROM users  WHERE email = 'umut@taskflow.dev'), 'admin'),
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'),
   (SELECT id FROM users  WHERE email = 'elif@taskflow.dev'), 'member'),
  -- ikinci yonetici: birden fazla admin olabildigini gostermek icin
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'),
   (SELECT id FROM users  WHERE email = 'ayse@taskflow.dev'), 'admin');

-- listeler
INSERT INTO lists (board_id, title, position) VALUES
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'Yapılacak', 0),
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'Yapılıyor', 1),
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'Bitti',     2);

-- etiketler (board'a ozel)
INSERT INTO labels (board_id, name, color) VALUES
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'Acil',       '#eb5a46'),
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'Hata',       '#f2d600'),
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'Özellik',    '#61bd4f'),
  ((SELECT id FROM boards WHERE name = 'Yaz Stajı Görev Panosu'), 'İyileştirme','#0079bf');

-- kartlar. liste id'lerini basliga gore seciyorum
-- "yapilacak" listesi
INSERT INTO cards (list_id, title, description, position, due_date, assigned_to) VALUES
  ((SELECT id FROM lists WHERE title = 'Yapılacak'),
   'Veritabanı şemasını tasarla', 'ER diyagramı çıkar ve schema.sql yaz.', 0, DATE '2026-08-05',
   (SELECT id FROM users WHERE email = 'umut@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Yapılacak'),
   'JWT auth akışını planla', 'register/login uç noktaları ve middleware.', 1, DATE '2026-08-07',
   (SELECT id FROM users WHERE email = 'umut@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Yapılacak'),
   'Tailwind ile arayüz taslağı', 'Login ve board detay ekranlarının taslağı.', 2, DATE '2026-08-09',
   (SELECT id FROM users WHERE email = 'elif@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Yapılacak'),
   'Postman koleksiyonu oluştur', 'Tüm uç noktalar için örnek istekler.', 3, NULL,
   (SELECT id FROM users WHERE email = 'ayse@taskflow.dev'));

-- "yapiliyor" listesi
INSERT INTO cards (list_id, title, description, position, due_date, assigned_to) VALUES
  ((SELECT id FROM lists WHERE title = 'Yapılıyor'),
   'Board CRUD uç noktaları', 'GET/POST/PUT/DELETE /api/boards.', 0, DATE '2026-08-10',
   (SELECT id FROM users WHERE email = 'umut@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Yapılıyor'),
   'Kart taşıma (move) mantığı', 'PATCH /api/cards/:id/move — position güncelleme.', 1, DATE '2026-08-12',
   (SELECT id FROM users WHERE email = 'elif@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Yapılıyor'),
   'Rol bazlı yetkilendirme', 'admin/member kontrolü için middleware.', 2, DATE '2026-08-11',
   (SELECT id FROM users WHERE email = 'umut@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Yapılıyor'),
   'Swagger dokümantasyonu', 'Tüm uç noktalar için @openapi anotasyonları.', 3, DATE '2026-08-14',
   (SELECT id FROM users WHERE email = 'ayse@taskflow.dev'));

-- "bitti" listesi
INSERT INTO cards (list_id, title, description, position, due_date, assigned_to) VALUES
  ((SELECT id FROM lists WHERE title = 'Bitti'),
   'Proje iskeleti ve docker-compose', 'Repo yapısı ve PostgreSQL konteyneri.', 0, DATE '2026-08-03',
   (SELECT id FROM users WHERE email = 'umut@taskflow.dev')),
  ((SELECT id FROM lists WHERE title = 'Bitti'),
   'Depo (repo) kurulumu', 'git init ve ilk commit.', 1, DATE '2026-08-04',
   (SELECT id FROM users WHERE email = 'umut@taskflow.dev'));

-- kart etiketleri (ornek atamalar)
INSERT INTO card_labels (card_id, label_id) VALUES
  ((SELECT id FROM cards  WHERE title = 'Kart taşıma (move) mantığı'),
   (SELECT id FROM labels WHERE name = 'Özellik')),
  ((SELECT id FROM cards  WHERE title = 'Kart taşıma (move) mantığı'),
   (SELECT id FROM labels WHERE name = 'Acil')),
  ((SELECT id FROM cards  WHERE title = 'Rol bazlı yetkilendirme'),
   (SELECT id FROM labels WHERE name = 'Özellik')),
  ((SELECT id FROM cards  WHERE title = 'Veritabanı şemasını tasarla'),
   (SELECT id FROM labels WHERE name = 'İyileştirme'));
