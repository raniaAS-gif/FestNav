-- public.event_goers definition

-- Drop table

-- DROP TABLE public.event_goers;

CREATE TABLE public.event_goers (
	id_event_goers serial4 NOT NULL,
	nama varchar(100) NOT NULL,
	username varchar(50) NOT NULL,
	email varchar(150) NOT NULL,
	password_hash text NOT NULL,
	nomor_telepon varchar(30) NULL,
	dibuat_pada timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT event_goers_email_key UNIQUE (email),
	CONSTRAINT event_goers_pkey PRIMARY KEY (id_event_goers),
	CONSTRAINT event_goers_username_key UNIQUE (username)
);


-- public.jenis_fasilitas definition

-- Drop table

-- DROP TABLE public.jenis_fasilitas;

CREATE TABLE public.jenis_fasilitas (
	kode varchar(30) NOT NULL,
	nama_jenis varchar(60) NOT NULL,
	deskripsi_default text NULL,
	warna varchar(9) DEFAULT '#3B82F6'::character varying NOT NULL,
	urutan int4 DEFAULT 0 NOT NULL,
	aktif bool DEFAULT true NOT NULL,
	CONSTRAINT jenis_fasilitas_pkey PRIMARY KEY (kode)
);


-- public.pengelola definition

-- Drop table

-- DROP TABLE public.pengelola;

CREATE TABLE public.pengelola (
	id_pengelola serial4 NOT NULL,
	peran varchar(20) NOT NULL,
	nama varchar(100) NOT NULL,
	nama_organisasi varchar(150) NULL,
	deskripsi text NULL,
	username varchar(50) NOT NULL,
	email varchar(150) NOT NULL,
	password_hash text NOT NULL,
	nomor_telepon varchar(30) NULL,
	aktif bool DEFAULT true NOT NULL,
	dibuat_pada timestamptz DEFAULT now() NOT NULL,
	diubah_pada timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT pengelola_email_key UNIQUE (email),
	CONSTRAINT pengelola_peran_check CHECK (((peran)::text = ANY ((ARRAY['admin'::character varying, 'event_organizer'::character varying])::text[]))),
	CONSTRAINT pengelola_pkey PRIMARY KEY (id_pengelola),
	CONSTRAINT pengelola_username_key UNIQUE (username)
);


-- public."event" definition

-- Drop table

-- DROP TABLE public."event";

CREATE TABLE public."event" (
	id_event serial4 NOT NULL,
	id_organizer int4 NULL,
	nama_event varchar(150) NOT NULL,
	deskripsi text NULL,
	tanggal_mulai date NULL,
	tanggal_selesai date NULL,
	lokasi varchar(250) NULL,
	garis_lintang float8 NULL,
	garis_bujur float8 NULL,
	jenis_event varchar(50) NULL,
	tipe_lokasi varchar(20) DEFAULT 'outdoor'::character varying NOT NULL,
	mode_event varchar(20) DEFAULT 'interaktif'::character varying NOT NULL,
	sumber varchar(20) DEFAULT 'manual'::character varying NOT NULL,
	status_event varchar(20) DEFAULT 'draft'::character varying NOT NULL,
	poster_url text NULL,
	poster_public_id text NULL,
	dibuat_pada timestamptz DEFAULT now() NOT NULL,
	diubah_pada timestamptz DEFAULT now() NOT NULL,
	dipublish_pada timestamptz NULL,
	CONSTRAINT ck_event_lengkap_saat_terbit CHECK ((((status_event)::text = 'draft'::text) OR ((tanggal_mulai IS NOT NULL) AND (garis_lintang IS NOT NULL) AND (garis_bujur IS NOT NULL) AND (jenis_event IS NOT NULL)))),
	CONSTRAINT event_check CHECK (((tanggal_mulai IS NULL) OR (tanggal_selesai IS NULL) OR (tanggal_selesai >= tanggal_mulai))),
	CONSTRAINT event_garis_bujur_check CHECK (((garis_bujur >= ('-180'::integer)::double precision) AND (garis_bujur <= (180)::double precision))),
	CONSTRAINT event_garis_lintang_check CHECK (((garis_lintang >= ('-90'::integer)::double precision) AND (garis_lintang <= (90)::double precision))),
	CONSTRAINT event_mode_event_check CHECK (((mode_event)::text = ANY ((ARRAY['interaktif'::character varying, 'direktori'::character varying])::text[]))),
	CONSTRAINT event_pkey PRIMARY KEY (id_event),
	CONSTRAINT event_status_event_check CHECK (((status_event)::text = ANY ((ARRAY['draft'::character varying, 'published'::character varying, 'selesai'::character varying])::text[]))),
	CONSTRAINT event_sumber_check CHECK (((sumber)::text = ANY ((ARRAY['manual'::character varying, 'scraping'::character varying])::text[]))),
	CONSTRAINT event_tipe_lokasi_check CHECK (((tipe_lokasi)::text = ANY ((ARRAY['outdoor'::character varying, 'indoor'::character varying, 'campuran'::character varying])::text[]))),
	CONSTRAINT event_id_organizer_fkey FOREIGN KEY (id_organizer) REFERENCES public.pengelola(id_pengelola) ON DELETE SET NULL
);
CREATE INDEX idx_event_organizer ON public.event USING btree (id_organizer);
CREATE INDEX idx_event_status ON public.event USING btree (status_event);

-- Table Triggers

create trigger trg_event_diubah before
update
    on
    public.event for each row execute function set_diubah_pada();


-- public.favorit definition

-- Drop table

-- DROP TABLE public.favorit;

CREATE TABLE public.favorit (
	id_event_goers int4 NOT NULL,
	id_event int4 NOT NULL,
	dibuat_pada timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT favorit_pkey PRIMARY KEY (id_event_goers, id_event),
	CONSTRAINT favorit_id_event_fkey FOREIGN KEY (id_event) REFERENCES public."event"(id_event) ON DELETE CASCADE,
	CONSTRAINT favorit_id_event_goers_fkey FOREIGN KEY (id_event_goers) REFERENCES public.event_goers(id_event_goers) ON DELETE CASCADE
);


-- public.gambar_event definition

-- Drop table

-- DROP TABLE public.gambar_event;

CREATE TABLE public.gambar_event (
	id_gambar serial4 NOT NULL,
	id_event int4 NOT NULL,
	url_gambar text NOT NULL,
	public_id text NULL,
	jenis_gambar varchar(30) DEFAULT 'lainnya'::character varying NOT NULL,
	keterangan text NULL,
	waktu_diunggah timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT gambar_event_jenis_gambar_check CHECK (((jenis_gambar)::text = ANY ((ARRAY['foto_venue'::character varying, 'jadwal'::character varying, 'lainnya'::character varying])::text[]))),
	CONSTRAINT gambar_event_pkey PRIMARY KEY (id_gambar),
	CONSTRAINT gambar_event_id_event_fkey FOREIGN KEY (id_event) REFERENCES public."event"(id_event) ON DELETE CASCADE
);
CREATE INDEX idx_gambar_event ON public.gambar_event USING btree (id_event);


-- public.log_aktivitas definition

-- Drop table

-- DROP TABLE public.log_aktivitas;

CREATE TABLE public.log_aktivitas (
	id_log bigserial NOT NULL,
	id_pengelola int4 NULL,
	aksi varchar(50) NOT NULL,
	objek_tipe varchar(30) NULL,
	objek_id int4 NULL,
	deskripsi text NULL,
	waktu timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT log_aktivitas_pkey PRIMARY KEY (id_log),
	CONSTRAINT log_aktivitas_id_pengelola_fkey FOREIGN KEY (id_pengelola) REFERENCES public.pengelola(id_pengelola) ON DELETE SET NULL
);
CREATE INDEX idx_log_waktu ON public.log_aktivitas USING btree (waktu DESC);


-- public."map" definition

-- Drop table

-- DROP TABLE public."map";

CREATE TABLE public."map" (
	id_map serial4 NOT NULL,
	id_event int4 NOT NULL,
	nama_map varchar(100) NOT NULL,
	tipe_map varchar(20) DEFAULT 'outdoor'::character varying NOT NULL,
	level_lantai int4 NULL,
	urutan int4 DEFAULT 0 NOT NULL,
	is_utama bool DEFAULT false NOT NULL,
	status_map varchar(20) DEFAULT 'draft'::character varying NOT NULL,
	garis_lintang_pusat float8 NULL,
	garis_bujur_pusat float8 NULL,
	gambar_layout text NULL,
	gambar_public_id text NULL,
	tampilkan_denah bool DEFAULT false NOT NULL,
	barat_daya_lat float8 NULL,
	barat_daya_lng float8 NULL,
	timur_laut_lat float8 NULL,
	timur_laut_lng float8 NULL,
	rotasi float8 DEFAULT 0 NOT NULL,
	opasitas float8 DEFAULT 0.7 NOT NULL,
	dibuat_pada timestamptz DEFAULT now() NOT NULL,
	diubah_pada timestamptz DEFAULT now() NOT NULL,
	dipublish_pada timestamptz NULL,
	CONSTRAINT map_opasitas_check CHECK (((opasitas >= (0)::double precision) AND (opasitas <= (1)::double precision))),
	CONSTRAINT map_pkey PRIMARY KEY (id_map),
	CONSTRAINT map_status_map_check CHECK (((status_map)::text = ANY ((ARRAY['draft'::character varying, 'published'::character varying])::text[]))),
	CONSTRAINT map_tipe_map_check CHECK (((tipe_map)::text = ANY ((ARRAY['outdoor'::character varying, 'indoor'::character varying])::text[]))),
	CONSTRAINT map_id_event_fkey FOREIGN KEY (id_event) REFERENCES public."event"(id_event) ON DELETE CASCADE
);
CREATE INDEX idx_map_event ON public.map USING btree (id_event);
CREATE UNIQUE INDEX uq_map_utama ON public.map USING btree (id_event) WHERE is_utama;

-- Table Triggers

create trigger trg_cek_map_publish before
insert
    or
update
    of status_map on
    public.map for each row execute function cek_map_publish();
create trigger trg_map_diubah before
update
    on
    public.map for each row execute function set_diubah_pada();


-- public.request_publish definition

-- Drop table

-- DROP TABLE public.request_publish;

CREATE TABLE public.request_publish (
	id_request serial4 NOT NULL,
	id_event int4 NOT NULL,
	id_pengirim int4 NULL,
	catatan_pengirim text NULL,
	status_request varchar(20) DEFAULT 'menunggu'::character varying NOT NULL,
	catatan_admin text NULL,
	id_pemutus int4 NULL,
	waktu_dikirim timestamptz DEFAULT now() NOT NULL,
	waktu_diputuskan timestamptz NULL,
	CONSTRAINT request_publish_check CHECK ((((status_request)::text <> 'ditolak'::text) OR ((catatan_admin IS NOT NULL) AND (btrim(catatan_admin) <> ''::text)))),
	CONSTRAINT request_publish_check1 CHECK ((((status_request)::text <> ALL ((ARRAY['disetujui'::character varying, 'ditolak'::character varying])::text[])) OR (waktu_diputuskan IS NOT NULL))),
	CONSTRAINT request_publish_pkey PRIMARY KEY (id_request),
	CONSTRAINT request_publish_status_request_check CHECK (((status_request)::text = ANY ((ARRAY['menunggu'::character varying, 'disetujui'::character varying, 'ditolak'::character varying, 'dibatalkan'::character varying])::text[]))),
	CONSTRAINT request_publish_id_event_fkey FOREIGN KEY (id_event) REFERENCES public."event"(id_event) ON DELETE CASCADE,
	CONSTRAINT request_publish_id_pemutus_fkey FOREIGN KEY (id_pemutus) REFERENCES public.pengelola(id_pengelola) ON DELETE SET NULL,
	CONSTRAINT request_publish_id_pengirim_fkey FOREIGN KEY (id_pengirim) REFERENCES public.pengelola(id_pengelola) ON DELETE SET NULL
);
CREATE INDEX idx_request_event ON public.request_publish USING btree (id_event);
CREATE INDEX idx_request_pengirim ON public.request_publish USING btree (id_pengirim);
CREATE INDEX idx_request_status ON public.request_publish USING btree (status_request);


-- public.riwayat_request definition

-- Drop table

-- DROP TABLE public.riwayat_request;

CREATE TABLE public.riwayat_request (
	id_riwayat serial4 NOT NULL,
	id_request int4 NOT NULL,
	aksi varchar(30) NOT NULL,
	catatan text NULL,
	id_pelaku int4 NULL,
	waktu timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT riwayat_request_aksi_check CHECK (((aksi)::text = ANY ((ARRAY['dikirim'::character varying, 'ditolak'::character varying, 'keputusan_diubah'::character varying, 'disetujui'::character varying, 'dibatalkan'::character varying])::text[]))),
	CONSTRAINT riwayat_request_pkey PRIMARY KEY (id_riwayat),
	CONSTRAINT riwayat_request_id_pelaku_fkey FOREIGN KEY (id_pelaku) REFERENCES public.pengelola(id_pengelola) ON DELETE SET NULL,
	CONSTRAINT riwayat_request_id_request_fkey FOREIGN KEY (id_request) REFERENCES public.request_publish(id_request) ON DELETE CASCADE
);
CREATE INDEX idx_riwayat_request ON public.riwayat_request USING btree (id_request);


-- public.rute definition

-- Drop table

-- DROP TABLE public.rute;

CREATE TABLE public.rute (
	id_rute serial4 NOT NULL,
	id_map int4 NOT NULL,
	nama_rute varchar(100) NULL,
	titik_awal varchar(100) NULL,
	titik_akhir varchar(100) NULL,
	bentuk_jalur_rute public.geometry(linestring, 4326) NOT NULL,
	jarak float8 NULL,
	akses_penggunaan varchar(20) DEFAULT 'umum'::character varying NOT NULL,
	CONSTRAINT rute_akses_penggunaan_check CHECK (((akses_penggunaan)::text = ANY ((ARRAY['umum'::character varying, 'vip'::character varying, 'staf'::character varying])::text[]))),
	CONSTRAINT rute_pkey PRIMARY KEY (id_rute),
	CONSTRAINT rute_id_map_fkey FOREIGN KEY (id_map) REFERENCES public."map"(id_map) ON DELETE CASCADE
);
CREATE INDEX idx_rute_geom ON public.rute USING gist (bentuk_jalur_rute);
CREATE INDEX idx_rute_map ON public.rute USING btree (id_map);

-- Table Triggers

create trigger trg_rute_bump after
insert
    or
delete
    or
update
    on
    public.rute for each row execute function bump_map_diubah();


-- public.sumber_scraping definition

-- Drop table

-- DROP TABLE public.sumber_scraping;

CREATE TABLE public.sumber_scraping (
	id_scraping serial4 NOT NULL,
	id_event int4 NULL,
	dipicu_oleh int4 NULL,
	nama_sumber varchar(100) NULL,
	url_sumber text NOT NULL,
	status_job varchar(20) DEFAULT 'antri'::character varying NOT NULL,
	tahap_saat_ini varchar(50) NULL,
	log_proses text NULL,
	pesan_error text NULL,
	hasil_mentah jsonb NULL,
	status_review varchar(30) DEFAULT 'menunggu_review'::character varying NOT NULL,
	waktu_scraping timestamptz DEFAULT now() NOT NULL,
	waktu_selesai timestamptz NULL,
	update_terakhir timestamptz DEFAULT now() NOT NULL,
	CONSTRAINT sumber_scraping_pkey PRIMARY KEY (id_scraping),
	CONSTRAINT sumber_scraping_status_job_check CHECK (((status_job)::text = ANY ((ARRAY['antri'::character varying, 'berjalan'::character varying, 'selesai'::character varying, 'gagal'::character varying, 'dibatalkan'::character varying])::text[]))),
	CONSTRAINT sumber_scraping_status_review_check CHECK (((status_review)::text = ANY ((ARRAY['menunggu_review'::character varying, 'disimpan'::character varying, 'dibuang'::character varying])::text[]))),
	CONSTRAINT sumber_scraping_dipicu_oleh_fkey FOREIGN KEY (dipicu_oleh) REFERENCES public.pengelola(id_pengelola) ON DELETE SET NULL,
	CONSTRAINT sumber_scraping_id_event_fkey FOREIGN KEY (id_event) REFERENCES public."event"(id_event) ON DELETE SET NULL
);
CREATE INDEX idx_scraping_status ON public.sumber_scraping USING btree (status_job, status_review);


-- public.fasilitas definition

-- Drop table

-- DROP TABLE public.fasilitas;

CREATE TABLE public.fasilitas (
	id_fasilitas serial4 NOT NULL,
	id_map int4 NOT NULL,
	kode_jenis varchar(30) NOT NULL,
	nama_fasilitas varchar(100) NOT NULL,
	deskripsi text NULL,
	bentuk public.geometry(polygon, 4326) NULL,
	titik_pin public.geometry(point, 4326) GENERATED ALWAYS AS (st_pointonsurface(bentuk)) STORED NULL,
	label_penanda varchar(4) GENERATED ALWAYS AS (inisial_label(nama_fasilitas::text)) STORED NULL,
	CONSTRAINT ck_fasilitas_bentuk_valid CHECK (((bentuk IS NULL) OR st_isvalid(bentuk))),
	CONSTRAINT fasilitas_pkey PRIMARY KEY (id_fasilitas),
	CONSTRAINT fasilitas_id_map_fkey FOREIGN KEY (id_map) REFERENCES public."map"(id_map) ON DELETE CASCADE,
	CONSTRAINT fasilitas_kode_jenis_fkey FOREIGN KEY (kode_jenis) REFERENCES public.jenis_fasilitas(kode) ON UPDATE CASCADE
);
CREATE INDEX idx_fasilitas_bentuk ON public.fasilitas USING gist (bentuk);
CREATE INDEX idx_fasilitas_jenis ON public.fasilitas USING btree (kode_jenis);
CREATE INDEX idx_fasilitas_map ON public.fasilitas USING btree (id_map);
CREATE INDEX idx_fasilitas_pin ON public.fasilitas USING gist (titik_pin);
CREATE INDEX idx_fasilitas_tanpa_zona ON public.fasilitas USING btree (id_map) WHERE (bentuk IS NULL);

-- Table Triggers

create trigger trg_fasilitas_bump after
insert
    or
delete
    or
update
    on
    public.fasilitas for each row execute function bump_map_diubah();


-- public.request_item definition

-- Drop table

-- DROP TABLE public.request_item;

CREATE TABLE public.request_item (
	id_item serial4 NOT NULL,
	id_request int4 NOT NULL,
	jenis_item varchar(10) NOT NULL,
	id_map int4 NULL,
	CONSTRAINT request_item_check CHECK (((((jenis_item)::text = 'event'::text) AND (id_map IS NULL)) OR (((jenis_item)::text = 'map'::text) AND (id_map IS NOT NULL)))),
	CONSTRAINT request_item_jenis_item_check CHECK (((jenis_item)::text = ANY ((ARRAY['event'::character varying, 'map'::character varying])::text[]))),
	CONSTRAINT request_item_pkey PRIMARY KEY (id_item),
	CONSTRAINT request_item_id_map_fkey FOREIGN KEY (id_map) REFERENCES public."map"(id_map) ON DELETE CASCADE,
	CONSTRAINT request_item_id_request_fkey FOREIGN KEY (id_request) REFERENCES public.request_publish(id_request) ON DELETE CASCADE
);
CREATE INDEX idx_request_item_map ON public.request_item USING btree (id_map);
CREATE INDEX idx_request_item_req ON public.request_item USING btree (id_request);