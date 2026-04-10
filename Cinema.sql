SET SERVEROUTPUT ON;
-- EXERCIȚIUL 4
----------------------------CREARE TABELE ȘI TRIGGER----------------------------
DROP TABLE ANGAJAT_RULARE;
DROP TABLE RECENZIE;
DROP TABLE BILET_LOC_RULARE;
DROP TABLE BILET;
DROP TABLE RULARE_FILM;
DROP TABLE DISTRIBUTIE;
DROP TABLE FILM;
DROP TABLE LOC;
DROP TABLE CLIENT;
DROP TABLE ANGAJAT;
DROP TABLE REGIZOR;
DROP TABLE ACTOR;
DROP TABLE PROMOTIE;
DROP TABLE SALA;

DROP SEQUENCE SALA_SEQ;
DROP SEQUENCE PROMOTIE_SEQ;
DROP SEQUENCE ACTOR_SEQ;
DROP SEQUENCE REGIZOR_SEQ;
DROP SEQUENCE ANGAJAT_SEQ;
DROP SEQUENCE CLIENT_SEQ;
DROP SEQUENCE LOC_SEQ;
DROP SEQUENCE FILM_SEQ;
DROP SEQUENCE RULARE_FILM_SEQ;
DROP SEQUENCE BILET_SEQ;

CREATE SEQUENCE SALA_SEQ START WITH 1;
CREATE SEQUENCE PROMOTIE_SEQ START WITH 1;
CREATE SEQUENCE ACTOR_SEQ START WITH 1;
CREATE SEQUENCE REGIZOR_SEQ START WITH 1;
CREATE SEQUENCE ANGAJAT_SEQ START WITH 1;
CREATE SEQUENCE CLIENT_SEQ START WITH 1;
CREATE SEQUENCE LOC_SEQ START WITH 1;
CREATE SEQUENCE FILM_SEQ START WITH 1;
CREATE SEQUENCE RULARE_FILM_SEQ START WITH 1;
CREATE SEQUENCE BILET_SEQ START WITH 1;


-- CREARE TABELE

CREATE TABLE SALA (
    id_sala NUMBER (6) DEFAULT SALA_SEQ.NEXTVAL PRIMARY KEY,

    denumire VARCHAR2(32) NOT NULL,
    tip_sala VARCHAR2(8) NOT NULL,

    CONSTRAINT denumire_unica_sala UNIQUE(denumire),
    CONSTRAINT verif_tip_sala CHECK(tip_sala IN ('STANDARD', 'IMAX', '3D', '4DX'))
);

CREATE TABLE PROMOTIE (
    id_promotie NUMBER(6) DEFAULT PROMOTIE_SEQ.NEXTVAL PRIMARY KEY,

    denumire VARCHAR2(32) NOT NULL,
    data_start DATE NOT NULL,
    data_sfarsit DATE,
    procent_reducere NUMBER(5,2) NOT NULL,

    CONSTRAINT denumire_unica_promotie UNIQUE(denumire),
    CONSTRAINT verif_perioada_promotie CHECK (data_sfarsit IS NULL OR data_start <= data_sfarsit),
    CONSTRAINT verif_procent_reducere CHECK (procent_reducere BETWEEN 0 AND 100)
);

CREATE TABLE ACTOR (
    id_actor NUMBER(6) DEFAULT ACTOR_SEQ.NEXTVAL PRIMARY KEY,

    nume VARCHAR2(32) NOT NULL,
    prenume VARCHAR2(32) NOT NULL,
    nume_scena VARCHAR2(64),
    data_nastere DATE NOT NULL,
    data_debut DATE,
    agentie VARCHAR2(32),
    tara_nastere VARCHAR2(32),
    oscar_actor VARCHAR2(4) NOT NULL,

    CONSTRAINT verif_debut_nastere_actor CHECK (data_debut IS NULL OR data_nastere <= data_debut),
    CONSTRAINT verif_oscar_actor CHECK (oscar_actor IN ('DA', 'NU'))
);

CREATE TABLE REGIZOR (
    id_regizor NUMBER(6) DEFAULT REGIZOR_SEQ.NEXTVAL PRIMARY KEY,

    nume VARCHAR2(32) NOT NULL,
    prenume VARCHAR2(32) NOT NULL,
    data_nastere DATE NOT NULL,
    data_debut DATE,
    tara_nastere VARCHAR2(32),
    oscar_regizor VARCHAR2(4) NOT NULL,

    CONSTRAINT verif_debut_nastere_regizor CHECK (data_debut IS NULL OR data_nastere <= data_debut),
    CONSTRAINT verif_oscar_regizor CHECK (oscar_regizor IN ('DA', 'NU'))
);

CREATE TABLE ANGAJAT (
    id_angajat NUMBER(6) DEFAULT ANGAJAT_SEQ.NEXTVAL PRIMARY KEY,

    nume VARCHAR2(32) NOT NULL,
    prenume VARCHAR2(32) NOT NULL,
    cnp VARCHAR2(13) NOT NULL,
    data_nastere DATE NOT NULL,
    data_angajare DATE NOT NULL,
    salariu NUMBER(7, 2) NOT NULL,
    functie VARCHAR2(16) NOT NULL,

    CONSTRAINT cnp_unic UNIQUE(cnp),
    
    CONSTRAINT verif_format_cnp CHECK (REGEXP_LIKE(cnp, '^[1-9][0-9]{12}$')),
    CONSTRAINT verif_salariu_angajat CHECK (salariu > 0),
    CONSTRAINT verif_data_angajare CHECK (data_angajare >= data_nastere),
    CONSTRAINT verif_functie_angajat CHECK (functie in ('PROIECTIONIST','SUPRAVEGHETOR', 'CURATENIE'))

);

CREATE TABLE CLIENT (
    id_client NUMBER(6) DEFAULT CLIENT_SEQ.NEXTVAL PRIMARY KEY,

    nume VARCHAR2(32) NOT NULL,
    prenume VARCHAR2(32) NOT NULL,
    telefon VARCHAR2(16),
    email VARCHAR2(32) NOT NULL,
    data_nastere DATE NOT NULL,
    data_inregistrare DATE NOT NULL,

    CONSTRAINT telefon_unic UNIQUE(telefon),
    CONSTRAINT email_unic UNIQUE(email),

    CONSTRAINT verif_format_telefon CHECK(telefon IS NULL OR REGEXP_LIKE(telefon, '^\+?[0-9]{10,15}$')),
    CONSTRAINT verif_format_email CHECK(REGEXP_LIKE(email,'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')),
    CONSTRAINT verif_inregistrare CHECK (data_nastere <= data_inregistrare)

);

CREATE TABLE LOC (
    id_loc NUMBER(6) DEFAULT LOC_SEQ.NEXTVAL PRIMARY KEY,
    id_sala NUMBER(6) NOT NULL,

    rand NUMBER(3) NOT NULL, 
    coloana NUMBER(3) NOT NULL,
    tip_loc VARCHAR2(16) NOT NULL,

    CONSTRAINT loc_fk_sala FOREIGN KEY (id_sala) REFERENCES SALA(id_sala),

    CONSTRAINT poz_sala_unica UNIQUE (id_sala, rand, coloana),

    CONSTRAINT verif_loc_rand CHECK (rand > 0),
    CONSTRAINT verif_loc_coloana CHECK (coloana > 0),
    CONSTRAINT verif_tip_loc CHECK (tip_loc IN ('STANDARD', 'VIP', '4DX', 'HANDICAP'))
);

CREATE TABLE FILM (

    id_film NUMBER(6) DEFAULT FILM_SEQ.NEXTVAL PRIMARY KEY,
    id_regizor NUMBER(6) NOT NULL,

    titlu VARCHAR2(64) NOT NULL,
    durata_minute NUMBER(4) NOT NULL,
    gen VARCHAR2(16),
    data_lansare DATE,
    nota_imdb NUMBER(3, 1),
    incasari_globale NUMBER(10),
    univers_cinematic VARCHAR2(32),

    CONSTRAINT film_fk_regizor FOREIGN KEY (id_regizor) REFERENCES REGIZOR(id_regizor),

    CONSTRAINT verif_durata_film CHECK (durata_minute > 0),
    CONSTRAINT verif_incasari_globale_film CHECK (incasari_globale IS NULL OR incasari_globale >= 0),
    CONSTRAINT verif_nota_imdb_film CHECK (nota_imdb IS NULL Or nota_imdb BETWEEN 0 AND 10)
);

CREATE TABLE DISTRIBUTIE (
    id_film NUMBER(6) NOT NULL,
    id_actor NUMBER(6) NOT NULL,

    rol VARCHAR2(32) NOT NULL,
    tip_rol VARCHAR2(32) NOT NULL,
    suma_castigata NUMBER(8),

    CONSTRAINT distributie_pk PRIMARY KEY (id_film, id_actor),
    CONSTRAINT distributie_fk_film FOREIGN KEY (id_film) REFERENCES FILM(id_film) ON DELETE CASCADE,
    CONSTRAINT distributie_fk_actor FOREIGN KEY (id_actor) REFERENCES ACTOR(id_actor) ON DELETE CASCADE,

    CONSTRAINT verif_suma_castigata_distributie CHECK (suma_castigata IS NULL OR suma_castigata >= 0),
    CONSTRAINT verif_tip_rol_distributie CHECK (tip_rol IN ('PRINCIPAL', 'SECUNDAR', 'CAMEO', 'FIGURANT'))
);

CREATE TABLE RULARE_FILM (
    id_rulare NUMBER(6) DEFAULT RULARE_FILM_SEQ.NEXTVAL PRIMARY KEY,
    id_film NUMBER(6) NOT NULL,
    id_promotie NUMBER(6),

    pret NUMBER(6, 2) NOT NULL,
    data_start DATE NOT NULL,
    limba_audio VARCHAR2(16) NOT NULL,
    limba_subtitrare VARCHAR2(16), -- NULL <=> rularea nu are subtitrări

    CONSTRAINT rulare_film_fk_film FOREIGN KEY (id_film) REFERENCES FILM(id_film),
    CONSTRAINT rulare_film_fk_promotie FOREIGN KEY (id_promotie) REFERENCES PROMOTIE(id_promotie) ON DELETE SET NULL,

    CONSTRAINT verif_pret_rulare CHECK (pret > 0)
);

CREATE TABLE BILET (
    id_bilet NUMBER(6) DEFAULT BILET_SEQ.NEXTVAL PRIMARY KEY,
    id_client NUMBER(6) NOT NULL,

    data_achizitie DATE NOT NULL, 
    canal_achizitie VARCHAR2(16) NOT NULL,
    tip_plata VARCHAR2(16) NOT NULL,

    CONSTRAINT bilet_fk_client FOREIGN KEY (id_client) REFERENCES CLIENT(id_client),

    CONSTRAINT verif_canal_achizitie_bilet CHECK (canal_achizitie IN ('SITE', 'APLICATIE')),
    CONSTRAINT verif_tip_plata_bilet CHECK (tip_plata IN ('CARD', 'TRANSFER'))
);

CREATE TABLE BILET_LOC_RULARE (
    id_bilet NUMBER(6) NOT NULL,
    id_loc NUMBER(6) NOT NULL,
    id_rulare NUMBER(6) NOT NULL,
    
    data_validare DATE,
    categorie_tarifare VARCHAR2(16) NOT NULL,

    CONSTRAINT blr_pk PRIMARY KEY (id_bilet, id_loc, id_rulare),
    CONSTRAINT blr_fk_bilet FOREIGN KEY (id_bilet) REFERENCES BILET(id_bilet) ON DELETE CASCADE,
    CONSTRAINT blr_fk_loc FOREIGN KEY (id_loc) REFERENCES LOC(id_loc),
    CONSTRAINT blr_fk_rulare FOREIGN KEY (id_rulare) REFERENCES RULARE_FILM(id_rulare),

    CONSTRAINT loc_pe_rulare_unic UNIQUE (id_rulare, id_loc),
    
    CONSTRAINT verif_categorie_tarifare CHECK (categorie_tarifare IN ('INTREG', 'STUDENT', 
                                                                'ELEV', 'SENIOR', 'COPIL'))

);

CREATE TABLE RECENZIE (
    id_client NUMBER(6) NOT NULL,
    id_film NUMBER(6) NOT NULL ,
    
    data_recenzie DATE DEFAULT SYSDATE NOT NULL,
    nota_generala NUMBER(3,1) NOT NULL,
    nota_actorie NUMBER(3,1) NOT NULL,
    nota_poveste NUMBER(3,1) NOT NULL,
    nota_efecte NUMBER(3,1) NOT NULL,
    recomandare VARCHAR2(4) NOT NULL,

    CONSTRAINT recenzie_pk PRIMARY KEY (id_client, id_film),
    CONSTRAINT recenzie_fk_client FOREIGN KEY (id_client) REFERENCES CLIENT(id_client) ON DELETE CASCADE,
    CONSTRAINT recenzie_fk_film FOREIGN KEY (id_film) REFERENCES FILM(id_film) ON DELETE CASCADE,

    CONSTRAINT verif_ng_recenzie CHECK (nota_generala BETWEEN 1 AND 10),
    CONSTRAINT verif_na_recenzie CHECK (nota_actorie BETWEEN 1 AND 10),
    CONSTRAINT verif_np_recenzie CHECK (nota_poveste BETWEEN 1 AND 10),
    CONSTRAINT verif_ne_recenzie CHECK (nota_efecte BETWEEN 1 AND 10),
    CONSTRAINT verif_recomandare CHECK (recomandare IN ('DA', 'NU'))
);

CREATE TABLE ANGAJAT_RULARE (
    id_rulare NUMBER(6) NOT NULL,
    id_angajat NUMBER(6) NOT NULL,
    
    stare_prezenta VARCHAR2(16) NOT NULL,
    ora_sosire DATE,
    ora_plecare DATE,

    CONSTRAINT angajat_rulare_pk PRIMARY KEY (id_rulare, id_angajat),
    CONSTRAINT angajat_rulare_fk_rulare FOREIGN KEY (id_rulare) REFERENCES RULARE_FILM(id_rulare) ON DELETE CASCADE,
    CONSTRAINT angajat_rulare_fk_angajat FOREIGN KEY (id_angajat) REFERENCES ANGAJAT(id_angajat),

    CONSTRAINT verif_stare_prezenta_ar CHECK (stare_prezenta IN ('PROGRAMAT', 'PREZENT', 'ABSENT')),
    CONSTRAINT verif_ore_in_ordine_ar CHECK (ora_plecare IS NULL OR (ora_sosire IS NOT NULL AND ora_sosire <= ora_plecare))

);

-- TRIGGERI

-- 1) ACTOR: date

CREATE OR REPLACE TRIGGER trigger_actor_date 
BEFORE INSERT OR UPDATE OF data_nastere, data_debut ON ACTOR
FOR EACH ROW
BEGIN

    IF UPDATING('data_nastere') AND :NEW.data_nastere != :OLD.data_nastere THEN
        RAISE_APPLICATION_ERROR(-20000, 'ACTOR: data nașterii nu poate fi actualizată!');
    END IF; 

    IF INSERTING AND :NEW.data_nastere >= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20001,'ACTOR: data nașterii trebuie să fie în trecut!');
    END IF;

    IF :NEW.data_debut iS NOT NULL AND :NEW.data_debut > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20002,'ACTOR: data debutului trebuie să fie în trecut!');
    END IF;
END;
/
--------------------------------------------------------------------------------

-- 2) REGIZOR: date

CREATE OR REPLACE TRIGGER trigger_regizor_date 
BEFORE INSERT OR UPDATE OF data_nastere, data_debut ON REGIZOR
FOR EACH ROW
BEGIN
    IF UPDATING('data_nastere') AND :NEW.data_nastere != :OLD.data_nastere THEN
        RAISE_APPLICATION_ERROR(-20003, 'REGIZOR: data nașterii nu poate fi actualizată!');
    END IF; 

    IF INSERTING AND :NEW.data_nastere >= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20004,'REGIZOR: data nașterii trebuie să fie în trecut!');
    END IF;

    IF :NEW.data_debut iS NOT NULL AND :NEW.data_debut > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20005,'REGIZOR: data debutului trebuie să fie în trecut!');
    END IF;
END;
/
--------------------------------------------------------------------------------


-- 3) ANGAJAT: date

CREATE OR REPLACE TRIGGER trigger_angajat_date 
BEFORE INSERT OR UPDATE OF data_nastere, data_angajare ON ANGAJAT
FOR EACH ROW
BEGIN

    IF UPDATING('data_nastere') AND :NEW.data_nastere != :OLD.data_nastere THEN
        RAISE_APPLICATION_ERROR(-20006, 'ANGAJAT: data nașterii nu poate fi actualizată!');
    END IF;

    IF UPDATING('data_angajare') AND :NEW.data_angajare != :OLD.data_angajare THEN
        RAISE_APPLICATION_ERROR(-20007, 'ANGAJAT: data angajării nu poate fi actualizată!');
    END IF; 

    IF INSERTING AND :NEW.data_nastere >= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20008,'ANGAJAT: data nașterii trebuie să fie în trecut!');
    END IF;

    IF INSERTING AND :NEW.data_angajare > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20009,'ANGAJAT: data angajării trebuie să fie în trecut!');
    END IF;
END;
/
--------------------------------------------------------------------------------

-- 4) CLIENT: date

CREATE OR REPLACE TRIGGER trigger_client_date 
BEFORE INSERT OR UPDATE OF data_nastere, data_inregistrare ON CLIENT
FOR EACH ROW
BEGIN
    IF UPDATING('data_nastere') AND :NEW.data_nastere != :OLD.data_nastere THEN
        RAISE_APPLICATION_ERROR(-20010, 'CLIENT: data nașterii nu poate fi actualizată!');
    END IF;

    IF UPDATING('data_inregistrare') AND :NEW.data_inregistrare != :OLD.data_inregistrare THEN
        RAISE_APPLICATION_ERROR(-20011, 'CLIENT: data înregistrării  nu poate fi actualizată!');
    END IF; 

    IF INSERTING AND :NEW.data_nastere >= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20012,'CLIENT: data nașterii trebuie să fie în trecut!');
    END IF;

    IF INSERTING AND :NEW.data_inregistrare > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20013,'CLIENT: data înregistrării trebuie să fie în trecut!');
    END IF;
END;
/
--------------------------------------------------------------------------------

-- 5) BILET: date  

CREATE OR REPLACE TRIGGER trigger_bilet_data_achizitie 
BEFORE INSERT OR UPDATE OF data_achizitie ON BILET
FOR EACH ROW
BEGIN

    IF UPDATING('data_achizitie') AND :NEW.data_achizitie != :OLD.data_achizitie THEN
        RAISE_APPLICATION_ERROR(-20014,'BILET: data achiziției nu poate fi actualizată!');
    END IF;

    IF INSERTING AND :NEW.data_achizitie > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20015,'BILET: data achiziției trebuie să fie în trecut!');
    END IF;
END;
/

--------------------------------------------------------------------------------

-- 6) ANGAJAT_RULARE: ore

CREATE OR REPLACE TRIGGER trigger_angajat_rulare_ore
BEFORE INSERT OR UPDATE OF ora_sosire, ora_plecare ON ANGAJAT_RULARE
FOR EACH ROW
BEGIN

    IF UPDATING('ora_sosire') THEN
        IF :OLD.ora_sosire IS NOT NULL AND (:NEW.ora_sosire IS NULL OR :NEW.ora_sosire != :OLD.ora_sosire) THEN
            RAISE_APPLICATION_ERROR(-20016, 'ANGAJAT_RULARE: ora sosirii nu poate fi actualizată!');
        END IF;
    END IF;

    IF UPDATING('ora_plecare') THEN
        IF :OLD.ora_plecare IS NOT NULL AND (:NEW.ora_plecare IS NULL OR :NEW.ora_plecare != :OLD.ora_plecare) THEN
            RAISE_APPLICATION_ERROR(-20017, 'ANGAJAT_RULARE: ora plecării nu poate fi actualizată!');
        END IF;
    END IF;

    IF :NEW.ora_sosire IS NOT NULL AND :NEW.ora_sosire > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20018,'ANGAJAT_RULARE: ora sosirii nu poate fi în viitor!');
    END IF;

    IF :NEW.ora_plecare IS NOT NULL AND :NEW.ora_plecare > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20019,'ANGAJAT_RULARE: ora plecării nu poate fi în viitor!');
    END IF;
END;
/


-- 7) RULARE_FILM - Rularea să nu fie înainte de data de lansare a filmului

CREATE OR REPLACE TRIGGER trigger_rulare_dupa_lansare_rf
BEFORE INSERT OR UPDATE OF id_film, data_start ON RULARE_FILM
FOR EACH ROW
DECLARE
    v_data_lansare FILM.data_lansare%TYPE;
BEGIN

    SELECT data_lansare INTO v_data_lansare
    FROM FILM
    WHERE id_film = :NEW.id_film;

    IF v_data_lansare IS NOT NULL AND v_data_lansare > :NEW.data_start THEN
        RAISE_APPLICATION_ERROR(-20020, 'RULARE_FILM: rularea nu poate fi înainte de data de lansare a filmului!');
    END IF;
END;
/

-- 8) ACTOR - Data de debut a unui actor să nu fie după data de lansare a 
-- celui mai vechi film în care joacă (dacă există)

CREATE OR REPLACE TRIGGER trigger_debut_actor_vs_primul_film
BEFORE INSERT OR UPDATE OF data_debut ON ACTOR
FOR EACH ROW
DECLARE
    v_data_min_film DATE;
BEGIN

    SELECT MIN(f.data_lansare) INTO v_data_min_film
    FROM DISTRIBUTIE d
    JOIN FILM  f ON f.id_film = d.id_film
    WHERE d.id_actor = :NEW.id_actor;

    IF v_data_min_film IS NOT NULL THEN
        IF :NEW.data_debut IS NULL OR :NEW.data_debut > v_data_min_film THEN
            RAISE_APPLICATION_ERROR(-20021, 'ACTOR: data debutului nu poate fi după primul film în care joacă (' 
                                    || TO_CHAR(v_data_min_film, 'YYYY-MM-DD') || ')!');
        END IF;
    END IF;
END;
/


-- 9) DISTRIBUTIE - verificare că actorul nu are debutul după data de lansare
-- a filmului în care joacă

CREATE OR REPLACE TRIGGER trigger_verif_distributie_debut_actor
BEFORE INSERT OR UPDATE OF id_actor, id_film ON DISTRIBUTIE
FOR EACH ROW
DECLARE
    v_debut DATE;
    v_data_film DATE;
BEGIN
    SELECT a.data_debut
    INTO v_debut
    FROM ACTOR a
    WHERE a.id_actor = :NEW.id_actor;

    SELECT f.data_lansare
    INTO v_data_film
    FROM FILM f
    WHERE f.id_film = :NEW.id_film;

    IF  v_debut IS NOT NULL AND v_debut > v_data_film THEN
        RAISE_APPLICATION_ERROR(-20022, 'DISTRIBUTIE: actorul are debutul (' 
        || TO_CHAR(v_debut, 'YYYY-MM-DD') ||') după data filmului (' 
        || TO_CHAR(v_data_film, 'YYYY-MM-DD') || ')!');
    END IF;
END;
/


-- 10) REGIZOR - Data de debut a unui regizor să nu fie după data de lansare a 
-- celui mai vechi film pe care l-a regizat (dacă există)

CREATE OR REPLACE TRIGGER trigger_debut_regizor_vs_primul_film
BEFORE INSERT OR UPDATE OF data_debut ON REGIZOR
FOR EACH ROW
DECLARE
    v_data_min_film DATE;
BEGIN
    SELECT MIN(f.data_lansare) INTO v_data_min_film
    FROM FILM f
    WHERE f.id_regizor = :NEW.id_regizor;

    IF v_data_min_film IS NOT NULL THEN
        IF :NEW.data_debut IS NULL OR :NEW.data_debut > v_data_min_film THEN
            RAISE_APPLICATION_ERROR(-20023, 'REGIZOR: data debutului nu poate fi după primul film regizat (' ||
                TO_CHAR(v_data_min_film,'YYYY-MM-DD') || ')!');
        END IF;
    END IF;
END;
/

-- 11) FILM - nu poate fi atribuit un film unui regizor care nu a debutat până la date
-- de lansare a filmului

CREATE OR REPLACE TRIGGER trigger_verif_film_debut_regizor
BEFORE INSERT OR UPDATE OF id_regizor, data_lansare ON FILM
FOR EACH ROW
DECLARE
    v_debut DATE;
BEGIN
    IF :NEW.data_lansare IS NULL THEN
        RETURN;
    END IF;

    SELECT r.data_debut INTO v_debut
    FROM REGIZOR r
    WHERE r.id_regizor = :NEW.id_regizor;

    IF v_debut IS NOT NULL AND v_debut > :NEW.data_lansare THEN
        RAISE_APPLICATION_ERROR(-20024, 'FILM: regizorul are debutul (' || TO_CHAR(v_debut,'YYYY-MM-DD') ||
                                ') după data filmului (' || TO_CHAR(:NEW.data_lansare,'YYYY-MM-DD') || ')!');
    END IF;
END;
/


-- 12) FILM - interzicere actualizare dată de lansare

CREATE OR REPLACE TRIGGER trigger_film_data_lansare
BEFORE UPDATE OF data_lansare ON FILM
FOR EACH ROW
BEGIN
    IF (:OLD.data_lansare IS NULL AND :NEW.data_lansare IS NOT NULL)
        OR (:OLD.data_lansare IS NOT NULL AND :NEW.data_lansare IS NULL )
        OR (:OLD.data_lansare IS NOT NULL AND :NEW.data_lansare IS NOT NULL AND :NEW.data_lansare != :OLD.data_lansare ) THEN
            RAISE_APPLICATION_ERROR(-20025, 'FILM: data lansării nu poate fi actualizată!');
    END IF;
END;
/


--------------------------------------------------------------------------------

-- 13) BILET_LOC_RULARE 
-- Pentru o rulare, locurile trebuie sa fie din aceeasi sală
-- Doua rulări nu se pot suprapune în aceeași sală 

-- pachet ajutător pentru memorarea id_rulare vizate de statement

CREATE OR REPLACE PACKAGE aux_blr_sala IS
    TYPE t_rulari_vizate IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
    rulari_vizate t_rulari_vizate;

END;
/

-- trigger resetare tablou indexat pentru rulări vizate de statement

CREATE OR REPLACE TRIGGER trigger_blr_aceeasi_sala_bf
BEFORE INSERT OR UPDATE OF id_rulare, id_loc ON BILET_LOC_RULARE
BEGIN
    aux_blr_sala.rulari_vizate.DELETE;
END;
/

-- trigger marcare rulări vizate de statement

CREATE OR REPLACE TRIGGER trigger_blr_aceeasi_sala_bf_row
BEFORE INSERT OR UPDATE OF id_rulare, id_loc ON BILET_LOC_RULARE
FOR EACH ROW
BEGIN
    IF :NEW.id_rulare IS NOT NULL THEN
        aux_blr_sala.rulari_vizate(:NEW.id_rulare) := TRUE;
    END IF;

    IF UPDATING AND :OLD.id_rulare IS NOT NULL THEN
        aux_blr_sala.rulari_vizate(:OLD.id_rulare) := TRUE;
    END IF;
END;
/

-- trigger verificare după statement

CREATE OR REPLACE TRIGGER trigger_blr_aceeasi_sala_af
AFTER INSERT OR UPDATE OF id_rulare, id_loc ON BILET_LOC_RULARE
DECLARE
    v_id_rulare PLS_INTEGER;
    v_nr_sali NUMBER;

    v_id_sala_rulare SALA.id_sala%TYPE;

    v_start_rulare RULARE_FILM.data_start%TYPE;
    v_sfarsit_rulare RULARE_FILM.data_start%TYPE;
    v_durata_film FILM.durata_minute%TYPE;

    v_nr_suprapuneri NUMBER;
BEGIN

    -- verificare toate locurile din aceeași sală
    v_id_rulare := aux_blr_sala.rulari_vizate.FIRST;

    WHILE v_id_rulare IS NOT NULL LOOP
        SELECT COUNT(DISTINCT l.id_sala) INTO v_nr_sali
        FROM BILET_LOC_RULARE blr
        JOIN LOC l ON l.id_loc = blr.id_loc
        WHERE blr.id_rulare = v_id_rulare;

        IF v_nr_sali > 1 THEN
            RAISE_APPLICATION_ERROR(-20026, 'BILET_LOC_RULARE: pentru rularea cu id-ul '
                    || v_id_rulare || ' există locuri din săli diferite!');
        END IF;

        -- verificare că nu există rulări care se suprapun in aceeași sală
        IF v_nr_sali = 1 THEN

            SELECT MIN(l.id_sala) INTO v_id_sala_rulare
            FROM BILET_LOC_RULARE blr
            JOIN LOC l ON l.id_loc = blr.id_loc
            WHERE blr.id_rulare = v_id_rulare;

            SELECT rf.data_start, f.durata_minute INTO v_start_rulare, v_durata_film
            FROM RULARE_FILM rf
            JOIN FILM f ON f.id_film = rf.id_film
            WHERE rf.id_rulare = v_id_rulare;

            v_sfarsit_rulare := v_start_rulare + (v_durata_film/1440);

            -- gasire altă rulare legată de această sală care se suprapune, dacă
            -- există

            SELECT COUNT(*) INTO v_nr_suprapuneri
            FROM RULARE_FILM rf2
            JOIN FILM f2 ON f2.id_film= rf2.id_film
            WHERE rf2.id_rulare != v_id_rulare
            AND v_start_rulare < (rf2.data_start + (f2.durata_minute/1440))
            AND rf2.data_start < v_sfarsit_rulare
            AND EXISTS (
                SELECT 1
                FROM BILET_LOC_RULARE blr2
                JOIN LOC l2 ON l2.id_loc = blr2.id_loc
                WHERE blr2.id_rulare = rf2.id_rulare
                AND l2.id_sala = v_id_sala_rulare
            );

            IF v_nr_suprapuneri > 0 THEN
                RAISE_APPLICATION_ERROR(-20027, 'BILET_LOC_RULARE: rularea cu id-ul '
                    || v_id_rulare || ' se suprapune cu altă rulare în aceeași sală (id_sala: ' 
                    || v_id_sala_rulare|| ')');
            END IF;

        END IF;

        v_id_rulare := aux_blr_sala.rulari_vizate.NEXT(v_id_rulare);
    END LOOP;

    aux_blr_sala.rulari_vizate.DELETE;
END;
/

--------------------------------------------------------------------------------

-- 14) BILET_LOC_RULARE
-- validarea nu poate fi în viitor sau după terminarea rulării
-- validarea nu se poate fi înainte de achiziția biletului
-- nu se poate revalida

CREATE OR REPLACE TRIGGER trigger_data_validare_blr
BEFORE INSERT OR UPDATE OF data_validare ON BILET_LOC_RULARE
FOR EACH ROW
DECLARE
    v_data_achizitie BILET.data_achizitie%TYPE;
    v_durata_film FILM.durata_minute%TYPE;
    v_start_rulare RULARE_FILM.data_start%TYPE;
    v_sfarsit_rulare RULARE_FILM.data_start%TYPE;
BEGIN
    IF UPDATING THEN

        IF ((:OLD.data_validare IS NULL AND :NEW.data_validare IS NULL) OR
            (:OLD.data_validare IS NOT NULL AND :NEW.data_validare IS NOT NULL AND 
            :OLD.data_validare = :NEW.data_validare)) THEN
            RETURN;
        END IF;

        IF :OLD.data_validare IS NOT NULL AND :NEW.data_validare IS NULL THEN
            RAISE_APPLICATION_ERROR(-20030,'BILET_LOC_RULARE: validarea nu poate fi anulată!');
        END IF;

        IF :OLD.data_validare IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(-20031,'BILET_LOC_RULARE: biletul a fost deja validat!');
        END IF;

    END IF;

    IF :NEW.data_validare IS NOT NULL THEN
        IF :NEW.data_validare > SYSDATE THEN
            RAISE_APPLICATION_ERROR(-20032,'BILET_LOC_RULARE: data validării nu poate fi în viitor!');
        END IF;

        SELECT data_achizitie INTO v_data_achizitie
        FROM BILET 
        WHERE id_bilet = :NEW.id_bilet;

        SELECT f.durata_minute, rf.data_start INTO v_durata_film, v_start_rulare
        FROM RULARE_FILM rf
        JOIN FILM f ON rf.id_film = f.id_film
        WHERE rf.id_rulare = :NEW.id_rulare;

        v_sfarsit_rulare := v_start_rulare + (v_durata_film/1440);

        IF :NEW.data_validare < v_data_achizitie THEN
            RAISE_APPLICATION_ERROR(-20033,'BILET_LOC_RULARE: data validării nu poate fi înainte de data achiziției biletului!');
        ELSIF :NEW.data_validare > v_sfarsit_rulare THEN
            RAISE_APPLICATION_ERROR(-20034,'BILET_LOC_RULARE: data validării nu poate fi după sfârșitul rulării!');
        END IF;
    END IF;
END;
/

--------------------------------------------------------------------------------

-- 15) RECENZIE 
-- Un client nu poate lăsa o recenzie dacă nu a văzut filmul (nu a participat la o rulare a sa)
-- RULARE_FILM.data_start <= RECENZIE.data_recenzie

CREATE OR REPLACE TRIGGER trigger_recenzie_bilet_vizionare
BEFORE INSERT OR UPDATE OF id_client, id_film, data_recenzie ON RECENZIE
FOR EACH ROW
DECLARE
    v_nr_rulari_vizionate NUMBER;
BEGIN

    IF :NEW.data_recenzie IS NULL THEN
        :NEW.data_recenzie := SYSDATE;
    END IF;

    IF :NEW.data_recenzie > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20040, 'RECENZIE: data recenziei nu poate fi în viitor!');
    END IF;

    SELECT COUNT(*) INTO v_nr_rulari_vizionate
    FROM BILET b
    JOIN BILET_LOC_RULARE blr ON b.id_bilet = blr.id_bilet
    JOIN RULARE_FILM rf ON rf.id_rulare = blr.id_rulare
    WHERE b.id_client = :NEW.id_client
    AND rf.id_film = :NEW.id_film
    AND blr.data_validare IS NOT NULL AND blr.data_validare <= :NEW.data_recenzie
    AND rf.data_start <= :NEW.data_recenzie;

    IF v_nr_rulari_vizionate = 0 THEN
        RAISE_APPLICATION_ERROR(-20041, 'RECENZIE: o recenzie poate fi lăsată doar dacă clientul a participat la o vizionare a filmului înainte de a lăsa recenzia');
    END IF;

END;
/

--------------------------------------------------------------------------------

-- 16) RULARE_FILM: O promoție asociată unei rulări trebuie să fie activă la 
-- data rulării filmului

CREATE OR REPLACE TRIGGER trigger_promotie_activa_rf
BEFORE INSERT OR UPDATE OF id_film, id_promotie, data_start ON RULARE_FILM
FOR EACH ROW
DECLARE
    v_start_promo PROMOTIE.data_start%TYPE;
    v_sfarsit_promo PROMOTIE.data_sfarsit%TYPE;
    v_durata_rulare FILM.durata_minute%TYPE;
    v_data_sfarsit_rulare RULARE_FILM.data_start%TYPE;
BEGIN 

    IF :NEW.id_promotie IS NULL THEN
        RETURN;
    END IF;

    SELECT data_start, data_sfarsit INTO v_start_promo, v_sfarsit_promo
    FROM PROMOTIE
    WHERE id_promotie = :NEW.id_promotie;

    SELECT durata_minute INTO v_durata_rulare
    FROM FILM
    WHERE id_film = :NEW.id_film;

    v_data_sfarsit_rulare := :NEW.data_start + (v_durata_rulare/1440);

    IF :NEW.data_start < v_start_promo THEN
        RAISE_APPLICATION_ERROR(-20050, 'RULARE_FILM: promoția aleasă nu este activă la începutul rulării');
    END IF;

    IF v_sfarsit_promo IS NOT NULL AND v_data_sfarsit_rulare > v_sfarsit_promo THEN
        RAISE_APPLICATION_ERROR(-20051, 'RULARE_FILM: promoția aleasă nu este activă la sfârșitul rulării');
    END IF;
END;
/

--------------------------------------------------------------------------------

-- 17) ANGAJAT_RULARE - consistență între stare prezență și orele 
-- de sosire și plecare

CREATE OR REPLACE TRIGGER trigger_stare_prezenta_ar
BEFORE INSERT OR UPDATE OF stare_prezenta, ora_sosire, ora_plecare ON ANGAJAT_RULARE
FOR EACH ROW
BEGIN
    IF :NEW.stare_prezenta = 'PREZENT' THEN
        IF :NEW.ora_sosire IS NULL THEN
            RAISE_APPLICATION_ERROR(-20060, 'ANGAJAT_RULARE: dacă angajatul este PREZENT, ora de sosire nu poate fi nulă');
        END IF;
    ELSIF :NEW.stare_prezenta IN ('PROGRAMAT', 'ABSENT') THEN
        IF :NEW.ora_sosire IS NOT NULL OR :NEW.ora_plecare IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(-20061, 'ANGAJAT_RULARE: dacă angajatul este PROGRAMAT/ABSENT, orele de sosire și plecare trebuie să fie nule');
        END IF;
    END IF;
END;
/

--------------------------------------------------------------------------------

-- 18) ANGAJAT_RULARE 
-- un angajat nu poate fi atribuit la rulari care au loc simultan
-- o rulare poate avea un singur proiecționist

-- pachete ajutătoare pentru anagajați vizați de update
-- și rulări (nr. proiecțonști și dacă a fost vizat de update)

CREATE OR REPLACE PACKAGE aux_ar_reguli IS
    TYPE t_info IS RECORD(nr_pr NUMBER, info NUMBER);

    TYPE t_angajati_vizati IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
    TYPE t_rulari IS TABLE OF t_info INDEX BY PLS_INTEGER;

    angajati_vizati t_angajati_vizati;
    rulari t_rulari;
END;
/

-- trigger inițializare tablouri indexate

CREATE OR REPLACE TRIGGER trigger_ar_reguli_bf
BEFORE INSERT OR UPDATE OF id_angajat, id_rulare ON ANGAJAT_RULARE
BEGIN
    aux_ar_reguli.angajati_vizati.DELETE;
    aux_ar_reguli.rulari.DELETE;

    FOR r IN (SELECT rf.id_rulare, SUM(CASE WHEN a.functie = 'PROIECTIONIST' THEN 1 ELSE 0 END) AS nr_pr
              FROM RULARE_FILM rf
              LEFT JOIN ANGAJAT_RULARE ar ON ar.id_rulare = rf.id_rulare
              LEFT JOIN ANGAJAT a ON a.id_angajat = ar.id_angajat
              GROUP BY rf.id_rulare) LOOP
        aux_ar_reguli.rulari(r.id_rulare).nr_pr :=  r.nr_pr;
        aux_ar_reguli.rulari(r.id_rulare).info := 0;
    END LOOP;
END;
/

-- trigger marcare angajați vizați și rulări vizate de statement

CREATE OR REPLACE TRIGGER trigger_ar_reguli_bf_row 
BEFORE INSERT OR UPDATE OF id_angajat, id_rulare ON ANGAJAT_RULARE
FOR EACH ROW
DECLARE
    v_new_functie ANGAJAT.functie%TYPE;
    v_old_functie ANGAJAT.functie%TYPE;
BEGIN
    
    aux_ar_reguli.angajati_vizati(:NEW.id_angajat) := TRUE;
    
    IF UPDATING THEN
        IF :OLD.id_angajat IS NOT NULL AND :OLD.id_angajat != :NEW.id_angajat THEN
            aux_ar_reguli.angajati_vizati(:OLD.id_angajat) := TRUE;
        END IF;
    END IF;

    SELECT functie INTO v_new_functie
    FROM ANGAJAT
    WHERE id_angajat = :NEW.id_angajat;

    IF UPDATING THEN
        SELECT functie INTO v_old_functie
        FROM ANGAJAT
        WHERE id_angajat = :OLD.id_angajat;
    END IF;

    IF UPDATING THEN
        IF v_old_functie = 'PROIECTIONIST' THEN
            aux_ar_reguli.rulari(:OLD.id_rulare).nr_pr := aux_ar_reguli.rulari(:OLD.id_rulare).nr_pr - 1;
        END IF;
        aux_ar_reguli.rulari(:OLD.id_rulare).info := 1;
    END IF;

    aux_ar_reguli.rulari(:NEW.id_rulare).info := 1;
    IF v_new_functie = 'PROIECTIONIST' THEN
        aux_ar_reguli.rulari(:NEW.id_rulare).nr_pr := aux_ar_reguli.rulari(:NEW.id_rulare).nr_pr + 1;
    END IF;
END;
/

-- trigger verificare după statement

CREATE OR REPLACE TRIGGER trigger_ar_reguli_af
AFTER INSERT OR UPDATE OF id_angajat, id_rulare ON ANGAJAT_RULARE
DECLARE
    v_id_angajat ANGAJAT_RULARE.id_angajat%TYPE;
    v_id_rulare ANGAJAT_RULARE.id_rulare%TYPE;
    v_nr NUMBER;
BEGIN
    -- Suprapunere rulări pentru un angajat
    v_id_angajat := aux_ar_reguli.angajati_vizati.FIRST;
    WHILE v_id_angajat IS NOT NULL LOOP

        SELECT COUNT(*) INTO v_nr
        FROM ANGAJAT_RULARE ar1
        JOIN RULARE_FILM rf1 ON ar1.id_rulare = rf1.id_rulare
        JOIN FILM f1 ON f1.id_film = rf1.id_film
        WHERE ar1.id_angajat = v_id_angajat
        AND EXISTS (
            SELECT 1
            FROM ANGAJAT_RULARE ar2
            JOIN RULARE_FILM rf2 ON ar2.id_rulare = rf2.id_rulare
            JOIN FILM f2 ON f2.id_film = rf2.id_film
            WHERE ar2.id_angajat = ar1.id_angajat
            AND ar2.id_rulare != ar1.id_rulare -- rulări diferite
            AND rf1.data_start  < (rf2.data_start + (f2.durata_minute/1440)) -- start rf1 < sfarsit rf2
            AND rf2.data_start  < (rf1.data_start + (f1.durata_minute/1440)) -- start rf2 < sfarsit rf1
        );

        IF v_nr > 0 THEN
            RAISE_APPLICATION_ERROR(-20070, 'ANGAJAT_RULARE: angajatul cu id-ul ' || v_id_angajat || ' este asignat la rulări care se suprapun!');
        END IF;

        v_id_angajat := aux_ar_reguli.angajati_vizati.NEXT(v_id_angajat);
    END LOOP;

    -- Un singur proiecționist

    v_id_rulare := aux_ar_reguli.rulari.FIRST;
    WHILE v_id_rulare IS NOT NULL LOOP

        IF aux_ar_reguli.rulari(v_id_rulare).info = 1 
                        AND aux_ar_reguli.rulari(v_id_rulare).nr_pr > 1 THEN
            RAISE_APPLICATION_ERROR(-20071, 'ANGAJAT_RULARE: rularea cu id-ul ' 
                                    || v_id_rulare || ' are mai mult de un PROIECTIONIST (' 
                                    || aux_ar_reguli.rulari(v_id_rulare).nr_pr || ')!');
        END IF;

        v_id_rulare := aux_ar_reguli.rulari.NEXT(v_id_rulare);
    END LOOP;

    aux_ar_reguli.angajati_vizati.DELETE;
    aux_ar_reguli.rulari.DELETE;

END;
/

--------------------------------------------------------------------------------

-- 19) BILET_LOC_RULARE - Achiziția biletului să fie înainte rulării

CREATE OR REPLACE TRIGGER trigger_bilet_inainte_de_rulare_blr
BEFORE INSERT OR UPDATE OF id_bilet, id_rulare ON BILET_LOC_RULARE
FOR EACH ROW
DECLARE
    v_achizitie BILET.data_achizitie%TYPE;
    v_start_rulare RULARE_FILM.data_start%TYPE;
BEGIN
    SELECT data_achizitie INTO v_achizitie
    FROM BILET
    WHERE id_bilet = :NEW.id_bilet;

    SELECT data_start INTO v_start_rulare
    FROM RULARE_FILM
    WHERE id_rulare = :NEW.id_rulare;

    IF v_achizitie > v_start_rulare THEN
        RAISE_APPLICATION_ERROR(-20080, 'BILET_LOC_RULARE: achiziția biletului trebuie să aibe loc înainte de începerea rulării!');
    END IF;
END;
/

--------------------------------------------------------------------------------

-- 20) LOC 
-- Sala 4DX => doar locuri 4DX
-- Loc 4DX => o sala 4DX

CREATE OR REPLACE TRIGGER trigger_tip_loc_sala_4dx
BEFORE INSERT OR UPDATE OF id_sala, tip_loc ON LOC
FOR EACH ROW
DECLARE
    v_tip_sala SALA.tip_sala%TYPE;
BEGIN
    SELECT tip_sala INTO v_tip_sala
    FROM SALA
    WHERE id_sala = :NEW.id_sala;

    IF v_tip_sala = '4DX' AND :NEW.tip_loc != '4DX' THEN
        RAISE_APPLICATION_ERROR(-20090, 'LOC: într-o sală 4DX, toate locurile trebuie sa fie de tip 4DX!');
    END IF;

    IF v_tip_sala != '4DX' AND :NEW.tip_loc = '4DX' THEN
        RAISE_APPLICATION_ERROR(-20091, 'LOC: un loc 4DX poate exista doar într-o sală 4DX!');
    END IF;

END;
/

-- 21) SALA - verificare locuri după actualizarea tipului unei săli pentru a
-- nu strica reguliile:
-- Sala 4DX => doar locuri 4DX
-- Loc 4DX => o sala 4DX

CREATE OR REPLACE TRIGGER trigger_update_tip_sala_4dx
BEFORE UPDATE OF tip_sala ON SALA
FOR EACH ROW
DECLARE
    v_nr_invalide NUMBER;
BEGIN
    IF :OLD.tip_sala IS NOT NULL AND :OLD.tip_sala != '4DX'
                AND :NEW.tip_sala = '4DX' THEN
        
        SELECT COUNT(*) INTO v_nr_invalide
        FROM LOC
        WHERE id_sala = :NEW.id_sala
        AND tip_loc != '4DX';

        IF v_nr_invalide > 0 THEN
            RAISE_APPLICATION_ERROR(-20092, 'SALA: nu se poate seta tipul sălii la 4DX, deoarece exisstă locuri care nu sunt 4DX!');
        END IF;
    END IF; 

    IF :OLD.tip_sala IS NOT NULL AND :OLD.tip_sala = '4DX'
                AND :NEW.tip_sala != '4DX' THEN
        
        SELECT COUNT(*) INTO v_nr_invalide
        FROM LOC
        WHERE id_sala = :NEW.id_sala
        AND tip_loc = '4DX';

        IF v_nr_invalide > 0 THEN
            RAISE_APPLICATION_ERROR(-20093, 'SALA: nu se poate seta tipul sălii din 4DX la alt tip, deoarece exisstă locuri care sunt 4DX!');
        END IF;
    END IF; 

END;
/

--------------------------------------------------------------------------------

-- 22) LOC - maxim 500 de locuri într-o sală 

-- pachet ajutător pentru sălile vizate de statement

CREATE OR REPLACE PACKAGE aux_loc_max IS
    TYPE sala_info IS RECORD(nr NUMBER, info NUMBER);

    TYPE t_sali IS TABLE OF sala_info INDEX BY PLS_INTEGER;
    sali t_sali;
END aux_loc_max;
/

-- trigger resetare și inițializare tablou indexat pentru săli vizate
CREATE OR REPLACE TRIGGER trigger_loc_max_bf
BEFORE INSERT OR UPDATE OF id_sala ON LOC
BEGIN
    aux_loc_max.sali.DELETE;

    FOR sala IN (
        SELECT s.id_sala, COUNT(l.id_loc) nr_locuri
        FROM SALA s
        LEFT JOIN LOC l ON l.id_sala = s.id_sala
        GROUP BY s.id_sala) LOOP

        aux_loc_max.sali(sala.id_sala).nr := sala.nr_locuri;
        aux_loc_max.sali(sala.id_sala).info := 0;
    END LOOP;
END;
/

-- trigger marcare săli vizate de statement
CREATE OR REPLACE TRIGGER trigger_loc_max_bf_row
BEFORE INSERT OR UPDATE OF id_sala ON LOC
FOR EACH ROW
BEGIN

    IF INSERTING THEN
        aux_loc_max.sali(:NEW.id_sala).nr := aux_loc_max.sali(:NEW.id_sala).nr + 1;
        aux_loc_max.sali(:NEW.id_sala).info := 1;

        IF aux_loc_max.sali(:NEW.id_sala).nr > 500 THEN
            RAISE_APPLICATION_ERROR(-20094, 'LOC: Sala cu id-ul ' || :NEW.id_sala 
                || ' depășește limita de 500 de locuri - BF_ROW!');
        END IF;

    END IF;
    IF UPDATING THEN
        IF :OLD.id_sala != :NEW.id_sala THEN
            aux_loc_max.sali(:OLD.id_sala).nr := aux_loc_max.sali(:OLD.id_sala).nr - 1;
            aux_loc_max.sali(:OLD.id_sala).info := 1;

            aux_loc_max.sali(:NEW.id_sala).nr := aux_loc_max.sali(:NEW.id_sala).nr + 1;
            aux_loc_max.sali(:NEW.id_sala).info := 1;

            IF aux_loc_max.sali(:NEW.id_sala).nr > 500 THEN
                RAISE_APPLICATION_ERROR(-20094, 'LOC: Sala cu id-ul ' || :NEW.id_sala 
                    || ' depășește limita de 500 de locuri - BF_ROW!');
            END IF;

        END IF;

    END IF;
END;
/

-- trigger verificare după statement
CREATE OR REPLACE TRIGGER trigger_loc_max_af
AFTER INSERT OR UPDATE OF id_sala ON LOC
DECLARE
    v_id_sala PLS_INTEGER;
BEGIN
    v_id_sala := aux_loc_max.sali.FIRST;

    WHILE v_id_sala IS NOT NULL LOOP
        IF aux_loc_max.sali(v_id_sala).info = 1 AND aux_loc_max.sali(v_id_sala).nr > 500 THEN
            RAISE_APPLICATION_ERROR(-20095, 'LOC: Sala cu id-ul ' || v_id_sala ||
            ' depășește limita de 500 de locuri (' || aux_loc_max.sali(v_id_sala).nr || ') - AF.'
            );
        END IF;

        v_id_sala := aux_loc_max.sali.NEXT(v_id_sala);
    END LOOP;

    aux_loc_max.sali.DELETE;
END;
/

--------------------------------------------------------------------------------

-- 23) BILET_LOC_RULARE - Rularea trebuie să aiba un proiecționist asociat în
-- ANGAJAT_RULARE 

CREATE OR REPLACE TRIGGER trigger_necesitate_proiectionist_blr
BEFORE INSERT OR UPDATE OF id_rulare ON BILET_LOC_RULARE
FOR EACH ROW
DECLARE
    v_nr NUMBER;
BEGIN

    IF UPDATING AND :OLD.id_rulare = :NEW.id_rulare THEN
        RETURN;
    END IF;
    
    SELECT COUNT(*) INTO v_nr
    FROM ANGAJAT_RULARE ar
    JOIN ANGAJAT a ON a.id_angajat = ar.id_angajat
    WHERE ar.id_rulare = :NEW.id_rulare
    AND a.functie = 'PROIECTIONIST';

    IF v_nr = 0 THEN
    RAISE_APPLICATION_ERROR(-20096,'BILET_LOC_RULARE: rularea '|| :NEW.id_rulare ||' nu are proiecționist asignat!');
    END IF;
END;
/

COMMIT;

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

-- EXERCIȚIUL 5
------------------------------------INSERARE------------------------------------

-- SALA(#id_sala, denumire, tip_sala)

INSERT INTO SALA(id_sala, denumire, tip_sala) VALUES
(SALA_SEQ.NEXTVAL, 'Apollo', 'STANDARD');

INSERT INTO SALA(id_sala, denumire, tip_sala) VALUES
(SALA_SEQ.NEXTVAL, 'Infinty', 'IMAX');

INSERT INTO SALA(id_sala, denumire, tip_sala) VALUES
(SALA_SEQ.NEXTVAL, 'Anubis', '3D');

INSERT INTO SALA(id_sala, denumire, tip_sala) VALUES
(SALA_SEQ.NEXTVAL, 'Galaxy', '4DX');

INSERT INTO SALA(id_sala, denumire, tip_sala) VALUES
(SALA_SEQ.NEXTVAL, 'Olympus', 'IMAX');

INSERT INTO SALA(id_sala, denumire, tip_sala) VALUES
(SALA_SEQ.NEXTVAL, 'Atlantis', '4DX');

SELECT * FROM SALA;

-- PROMOTIE(#id_promotie, denumire, data_start, data_sfarsit, procent_reducere)

INSERT INTO PROMOTIE(id_promotie, denumire, data_start, data_sfarsit, procent_reducere) VALUES
(PROMOTIE_SEQ.NEXTVAL, 'Hello 2026', TO_DATE('2026-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-01-31 23:59:59', 'YYYY-MM-DD HH24:MI:SS'), 10);

INSERT INTO PROMOTIE(id_promotie, denumire, data_start, data_sfarsit, procent_reducere) VALUES
(PROMOTIE_SEQ.NEXTVAL, '20th anniversary discount', TO_DATE('2026-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-12-31 23:59:59', 'YYYY-MM-DD HH24:MI:SS'), 20);

INSERT INTO PROMOTIE(id_promotie, denumire, data_start, data_sfarsit, procent_reducere) VALUES
(PROMOTIE_SEQ.NEXTVAL, 'Special Offer', TO_DATE('2025-12-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 15);

INSERT INTO PROMOTIE(id_promotie, denumire, data_start, data_sfarsit, procent_reducere) VALUES
(PROMOTIE_SEQ.NEXTVAL, 'Half the price, double the fun', TO_DATE('2025-11-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-01-15 23:59:59', 'YYYY-MM-DD HH24:MI:SS'), 50);

INSERT INTO PROMOTIE(id_promotie, denumire, data_start, data_sfarsit, procent_reducere) VALUES
(PROMOTIE_SEQ.NEXTVAL, 'Execute Order 66', TO_DATE('2026-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-04 23:59:59', 'YYYY-MM-DD HH24:MI:SS'), 66);

INSERT INTO PROMOTIE(id_promotie, denumire, data_start, data_sfarsit, procent_reducere) VALUES
(PROMOTIE_SEQ.NEXTVAL, 'Back to school', TO_DATE('2026-09-01 00:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-10-31 23:59:59', 'YYYY-MM-DD HH24:MI:SS'), 25);

SELECT * FROM PROMOTIE;

-- ACTOR(#id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor)

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Murphy', 'Cillian', NULL, TO_DATE('1976-05-25', 'YYYY-MM-DD'), TO_DATE('2001-10-12', 'YYYY-MM-DD'), 'Lou Coulson Associates', 'Irlanda', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Downey Jr.', 'Robert', NULL, TO_DATE('1965-04-04', 'YYYY-MM-DD'), TO_DATE('1970-08-12', 'YYYY-MM-DD'), 'William Morris Endeavor', 'Statele Unite ale Americii', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Pugh', 'Florence', NULL, TO_DATE('1996-01-03', 'YYYY-MM-DD'), TO_DATE('2015-04-24', 'YYYY-MM-DD'), 'Creative Artists Agency', 'Regatul Unit', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Bale', 'Christian', NULL, TO_DATE('1974-01-30', 'YYYY-MM-DD'), TO_DATE('1987-12-11', 'YYYY-MM-DD'), 'Will W. and Boomer M.', 'Regatul Unit', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Ledger', 'Heath', NULL, TO_DATE('1979-04-04', 'YYYY-MM-DD'), TO_DATE('1997-05-01', 'YYYY-MM-DD'), 'Creative Artists Agency', 'Australia', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Micklewhite', 'Maurice', 'Michael Caine', TO_DATE('1933-03-14', 'YYYY-MM-DD'), TO_DATE('1956-09-02', 'YYYY-MM-DD'), 'Independent Talent Group', 'Regatul Unit', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Evans', 'Chris', NULL, TO_DATE('1981-06-13', 'YYYY-MM-DD'), TO_DATE('1997-12-31', 'YYYY-MM-DD'), 'Creative Artists Agency', 'Statele Unite ale Americii', 'NU');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Hemsworth', 'Chris', NULL, TO_DATE('1983-08-11', 'YYYY-MM-DD'), TO_DATE('2002-05-04', 'YYYY-MM-DD'), 'Creative Artists Agency', 'Australia', 'NU');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Saldaña', 'Zoe', NULL, TO_DATE('1978-06-19', 'YYYY-MM-DD'), TO_DATE('1999-05-26', 'YYYY-MM-DD'), 'Creative Artists Agency', 'Statele Unite ale Americii', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Worthington', 'Sam', NULL, TO_DATE('1976-08-02', 'YYYY-MM-DD'), TO_DATE('2000-10-05', 'YYYY-MM-DD'), 'William Morris Endeavor', 'Australia', 'NU');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Weaver', 'Sigourney', NULL, TO_DATE('1949-10-08', 'YYYY-MM-DD'), TO_DATE('1977-04-20', 'YYYY-MM-DD'), 'United Talent Agency', 'Statele Unite ale Americii', 'DA');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Pratt', 'Chris', NULL, TO_DATE('1979-06-21', 'YYYY-MM-DD'), TO_DATE('2000-01-01', 'YYYY-MM-DD'), 'United Talent Agency', 'Statele Unite ale Americii', 'NU');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Poulter', 'Will', NULL, TO_DATE('1993-01-28', 'YYYY-MM-DD'), TO_DATE('2008-04-04', 'YYYY-MM-DD'), 'Hamilton Hodell', 'Regatul Unit', 'NU');

INSERT INTO ACTOR(id_actor, nume, prenume, nume_scena, data_nastere, data_debut, agentie, tara_nastere, oscar_actor) VALUES
(ACTOR_SEQ.NEXTVAL, 'Thompson', 'Tessa', NULL, TO_DATE('1983-10-03', 'YYYY-MM-DD'), TO_DATE('2006-02-03', 'YYYY-MM-DD'), 'Creative Artists Agency', 'Statele Unite ale Americii', 'NU');


SELECT * FROM ACTOR;

-- REGIZOR(#id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor)

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Nolan', 'Christopher', TO_DATE('1970-07-30', 'YYYY-MM-DD'), TO_DATE('1999-11-05', 'YYYY-MM-DD'), 'Regatul Unit', 'DA');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Russo', 'Joe', TO_DATE('1971-07-18', 'YYYY-MM-DD'), TO_DATE('2002-09-30', 'YYYY-MM-DD'), 'Statele Unite ale Americii', 'NU');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Cameron', 'James', TO_DATE('1954-08-16', 'YYYY-MM-DD'), TO_DATE('1978-01-01', 'YYYY-MM-DD'), 'Canada', 'DA');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Gunn', 'James', TO_DATE('1966-09-05', 'YYYY-MM-DD'), TO_DATE('2006-03-31', 'YYYY-MM-DD'), 'Statele Unite ale Americii', 'NU');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Waititi', 'Taika', TO_DATE('1975-08-16', 'YYYY-MM-DD'), TO_DATE('2007-08-30', 'YYYY-MM-DD'), 'Noua Zeelandă', 'DA');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Tarantino', 'Quentin', TO_DATE('1963-03-27', 'YYYY-MM-DD'), TO_DATE('1992-10-08', 'YYYY-MM-DD'), 'Statele Unite ale Americii', 'DA');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Spielberg', 'Steven', TO_DATE('1946-12-18', 'YYYY-MM-DD'), TO_DATE('1964-03-24', 'YYYY-MM-DD'), 'Statele Unite ale Americii', 'DA');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Lucas', 'George', TO_DATE('1944-05-14', 'YYYY-MM-DD'), TO_DATE('1971-03-11', 'YYYY-MM-DD'), 'Statele Unite ale Americii', 'DA');

INSERT INTO REGIZOR(id_regizor, nume, prenume, data_nastere, data_debut, tara_nastere, oscar_regizor) VALUES
(REGIZOR_SEQ.NEXTVAL, 'Gerwig', 'Greta', TO_DATE('1983-08-04', 'YYYY-MM-DD'), TO_DATE('2008-03-01', 'YYYY-MM-DD'), 'Statele Unite ale Americii', 'DA');

SELECT * FROM REGIZOR;

-- ANGAJAT(#id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie)

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Chis', 'Corneliu', '1871207418155', TO_DATE('1987-12-07','YYYY-MM-DD'), TO_DATE('2024-02-12','YYYY-MM-DD'), 5400, 'PROIECTIONIST');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Grigorescu', 'Aurică', '1970615412391', TO_DATE('1997-06-15','YYYY-MM-DD'), TO_DATE('2024-02-12','YYYY-MM-DD'), 5400, 'PROIECTIONIST');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Simon', 'Dorin', '1740201411787', TO_DATE('1974-02-01','YYYY-MM-DD'), TO_DATE('2024-04-20','YYYY-MM-DD'), 5200, 'PROIECTIONIST');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Sava', 'Ecaterina', '6000516149060', TO_DATE('2000-05-16','YYYY-MM-DD'), TO_DATE('2024-06-20','YYYY-MM-DD'), 5350, 'PROIECTIONIST');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Stoian', 'Iuliana', '2950525010352', TO_DATE('1995-05-25','YYYY-MM-DD'), TO_DATE('2024-06-20','YYYY-MM-DD'), 5350, 'PROIECTIONIST');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Ivascu', 'Crin', '1870112413428', TO_DATE('1987-01-12','YYYY-MM-DD'), TO_DATE('2024-01-29','YYYY-MM-DD'), 4050, 'SUPRAVEGHETOR');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Tudor', 'Ramona', '2901204317207', TO_DATE('1990-12-04','YYYY-MM-DD'), TO_DATE('2024-01-29','YYYY-MM-DD'), 4150, 'SUPRAVEGHETOR');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Olariu', 'Mădălin', '1991206268400', TO_DATE('1999-12-06','YYYY-MM-DD'), TO_DATE('2024-02-21','YYYY-MM-DD'), 4150, 'SUPRAVEGHETOR');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Mateescu', 'Narcis', '5040606465281', TO_DATE('2004-06-06','YYYY-MM-DD'), TO_DATE('2024-02-21','YYYY-MM-DD'), 4150, 'SUPRAVEGHETOR');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Ciocan', 'Georgiana', '6040620046373', TO_DATE('2004-06-20','YYYY-MM-DD'), TO_DATE('2024-02-21','YYYY-MM-DD'), 4150, 'SUPRAVEGHETOR');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Dinu', 'Caius', '1850711410101', TO_DATE('1985-07-11','YYYY-MM-DD'), TO_DATE('2024-04-08','YYYY-MM-DD'), 4000, 'CURATENIE');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Boboc', 'Codruț', '1780616418428', TO_DATE('1978-06-16','YYYY-MM-DD'), TO_DATE('2024-04-08','YYYY-MM-DD'), 4000, 'CURATENIE');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Dima', 'Dorina', '2900616131759', TO_DATE('1990-06-16','YYYY-MM-DD'), TO_DATE('2024-07-18','YYYY-MM-DD'), 4000, 'CURATENIE');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Pop', 'Lăcrămioara', '2801216047947', TO_DATE('1980-12-16','YYYY-MM-DD'), TO_DATE('2024-07-20','YYYY-MM-DD'), 4000, 'CURATENIE');

INSERT INTO ANGAJAT(id_angajat, nume, prenume, cnp, data_nastere, data_angajare, salariu, functie) VALUES
(ANGAJAT_SEQ.NEXTVAL, 'Croitoru', 'Victor', '1841206410874', TO_DATE('1984-12-06','YYYY-MM-DD'), TO_DATE('2024-07-20','YYYY-MM-DD'), 4000, 'CURATENIE');

SELECT * FROM ANGAJAT;

-- CLIENT(#id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare)

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Molnar', 'Sorina', '0741166000', 'sorinamolnar@gmail.com', TO_DATE('1993-12-02','YYYY-MM-DD'), TO_DATE('2025-11-12','YYYY-MM-DD'));

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Fodor', 'Albert', '+40757086689', 'afodor@gmail.com', TO_DATE('1981-10-13','YYYY-MM-DD'), TO_DATE('2025-10-28','YYYY-MM-DD'));

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Mihalcea', 'Dan', NULL, 'dan_mihalcea@yahoo.com', TO_DATE('2003-12-22','YYYY-MM-DD'), TO_DATE('2025-12-05','YYYY-MM-DD'));

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Pintea', 'Florina', '0752440818', 'pinteaf@outlook.com', TO_DATE('2000-01-08','YYYY-MM-DD'), TO_DATE('2025-11-30','YYYY-MM-DD'));

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Paval', 'Dragos', '0763841153', 'pavaldedeman@gmail.com', TO_DATE('1966-06-22','YYYY-MM-DD'), TO_DATE('2025-10-06','YYYY-MM-DD'));

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Mihalache', 'Narcis', '+40747695282', 'nmihalace@yahoo.ro', TO_DATE('1971-04-30','YYYY-MM-DD'), TO_DATE('2025-12-20','YYYY-MM-DD'));

INSERT INTO CLIENT (id_client, nume, prenume, telefon, email, data_nastere, data_inregistrare) VALUES
(CLIENT_SEQ.NEXTVAL, 'Lupu', 'Georgiana', NULL, 'lupug@gmail.com', TO_DATE('2004-06-20','YYYY-MM-DD'), TO_DATE('2025-09-18','YYYY-MM-DD'));

SELECT * FROM CLIENT;

-- LOC(#id_loc, id_sala, rand, coloana, tip_loc)

-- procedură pentru ușurarea generării locurilor pentru o sală

CREATE OR REPLACE PROCEDURE gen_locuri_sala(p_id_sala SALA.id_sala%TYPE, 
                                            p_randuri NUMBER, 
                                            p_coloane NUMBER) AS
    v_tip_sala SALA.tip_sala%TYPE;
    v_tip_loc LOC.tip_loc%TYPE;
BEGIN
    IF p_randuri <= 0 OR p_coloane <=0 THEN
        RAISE_APPLICATION_ERROR(-20100, 'gen_locuri_sala: numărul de rânduri și de coloane trebuie sa fie > 0');
    END IF;
    
    IF p_randuri*p_coloane > 500 THEN
        RAISE_APPLICATION_ERROR(-20101, 'gen_locuri_sala: numărul de locuri trebuie să fie < 500');
    END IF;
    
    BEGIN
        SELECT tip_sala INTO v_tip_sala
        FROM SALA
        WHERE id_sala = p_id_sala;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20102, 'gen_locuri_sala: nu există sala cu id-ul ' || p_id_sala || '!');
    END;

    FOR r IN 1..p_randuri LOOP
        FOR c IN 1..p_coloane LOOP
            IF v_tip_sala = '4DX' THEN
                v_tip_loc := '4DX';
            ELSE 
                v_tip_loc := 'STANDARD';
            END IF;

            -- locuri HANDICAP
            IF v_tip_sala != '4DX' AND r = 1 AND c IN (1, 2) THEN
                v_tip_loc := 'HANDICAP';
            END IF;

            -- locuri VIP (dacă sala nu e 4DX)

            IF v_tip_sala != '4DX' AND r = p_randuri THEN
                v_tip_loc := 'VIP';
            END IF;

            INSERT INTO LOC(id_loc, id_sala, rand, coloana, tip_loc) VALUES
            (LOC_SEQ.NEXTVAL, p_id_sala, r, c, v_tip_loc);
        END LOOP;
    END LOOP;
END gen_locuri_sala;
/

-- generare locuri

BEGIN

  -- Sala Apollo (id_sala = 1) -- STANDARD
  gen_locuri_sala(1, 10, 12);

  -- Sala Infinity (id_sala = 2) -- IMAX
  gen_locuri_sala(2, 12, 16);

  -- Sala Anubis (id_sala = 3) -- 3D
  gen_locuri_sala(3, 10, 14);

  -- Sala Galaxy (id_sala = 4) -- 4DX
  gen_locuri_sala(4, 8, 10);

  -- Sala Olympus (id_sala = 5) -- STANDARD
  gen_locuri_sala(5, 10, 12);

  -- Sala Atlantis (id_sala = 6) -- STANDARD
  gen_locuri_sala(6, 10, 12);

END;
/

SELECT * FROM LOC;

-- FILM(#id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic)

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 1, 'Oppenheimer', 180, 'Thriller', TO_DATE('2023-07-21','YYYY-MM-DD'), 8.2, 975811333, NULL);

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 1, 'Batman Begins', 140, 'Actiune', TO_DATE('2005-06-06','YYYY-MM-DD'), 8.2 , 375550730, 'The Nolanverse');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 1, 'The Dark Knight', 152, 'Actiune', TO_DATE('2008-07-25','YYYY-MM-DD'), 9.1, 1008294632, 'The Nolanverse');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 1, 'The Dark Knight Rises', 164, 'Actiune', TO_DATE('2012-07-16','YYYY-MM-DD'), 8.4, 1085199115, 'The Nolanverse');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 2, 'Avengers: Infinity War', 181, 'Actiune', TO_DATE('2018-04-25','YYYY-MM-DD'), 8.4, 2052415039, 'Marvel Cinematic Universe');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 2, 'Avengers: Endgame', 181, 'Actiune', TO_DATE('2019-04-26','YYYY-MM-DD'), 8.4, 2799439100, 'Marvel Cinematic Universe');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 3, 'Avatar', 162, 'SF', TO_DATE('2009-12-16','YYYY-MM-DD'), 7.9, 2923710708, 'Avatar');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 3, 'Avatar: The Way of Water', 192, 'SF', TO_DATE('2022-12-14','YYYY-MM-DD'), 7.5, 2343477301, 'Avatar');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 3, 'Avatar: Fire and Ash', 197, 'SF', TO_DATE('2025-12-17','YYYY-MM-DD'), 7.4, 851695254, 'Avatar');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 4, 'Guardians of the Galaxy Vol. 3', 150, 'Actiune', TO_DATE('2023-05-13','YYYY-MM-DD'), 7.9, 845555777, 'Marvel Cinematic Universe');

INSERT INTO FILM(id_film, id_regizor, titlu, durata_minute, gen, data_lansare, nota_imdb, incasari_globale, univers_cinematic) VALUES
(FILM_SEQ.NEXTVAL, 5, 'Thor: Love and Thunder', 118, 'Actiune', TO_DATE('2022-07-06','YYYY-MM-DD'), 6.1, 760928081, 'Marvel Cinematic Universe');

SELECT * FROM FILM;
SELECT * FROM ACTOR;

-- DISTRIBUTIE(#id_film, #id_actor, rol, tip_rol, suma_castigata)

-- Oppenheimer
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Oppenheimer'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Murphy' AND prenume = 'Cillian'),
 'J. Robert Oppenheimer', 'PRINCIPAL', 10000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Oppenheimer'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Downey Jr.' AND prenume = 'Robert'),
 'Lewis Strauss', 'SECUNDAR', 4000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Oppenheimer'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Pugh' AND prenume = 'Florence'),
 'Jean Tatlock', 'SECUNDAR', 1000000);

-- Batman Begins
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Batman Begins'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Bale' AND prenume = 'Christian'),
 'Bruce Wayne', 'PRINCIPAL', 9000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Batman Begins'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Micklewhite' AND prenume = 'Maurice'),
 'Alfred Pennyworth', 'SECUNDAR', 2000000);

-- The Dark Knight
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Bale' AND prenume = 'Christian'),
 'Bruce Wayne', 'PRINCIPAL', 30000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Ledger' AND prenume = 'Heath'),
 'The Joker', 'PRINCIPAL', 20000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Micklewhite' AND prenume = 'Maurice'),
 'Alfred Pennyworth', 'SECUNDAR', 6000000);

-- The Dark Knight Rises
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight Rises'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Bale' AND prenume = 'Christian'),
 'Bruce Wayne', 'PRINCIPAL', 15000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight Rises'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Micklewhite' AND prenume = 'Maurice'),
 'Alfred Pennyworth', 'SECUNDAR', 3000000);

-- Avengers: Infinity War
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Infinity War'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Downey Jr.' AND prenume = 'Robert'),
 'Tony Stark', 'PRINCIPAL', 75000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Infinity War'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Evans' AND prenume = 'Chris'),
 'Steve Rogers', 'PRINCIPAL', 20000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Infinity War'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Hemsworth' AND prenume = 'Chris'),
 'Thor Odinson', 'PRINCIPAL', 20000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Infinity War'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Saldaña' AND prenume = 'Zoe'),
 'Gamora', 'SECUNDAR', 4000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Infinity War'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Pratt' AND prenume = 'Chris'),
 'Peter Quill', 'SECUNDAR', 5000000);

-- Avengers: Endgame
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Downey Jr.' AND prenume = 'Robert'),
 'Tony Stark', 'PRINCIPAL', 75000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Evans' AND prenume = 'Chris'),
 'Steve Rogers', 'PRINCIPAL', 20000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Hemsworth' AND prenume = 'Chris'),
 'Thor Odinson', 'PRINCIPAL', 20000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Saldaña' AND prenume = 'Zoe'),
 'Gamora', 'SECUNDAR', 11000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Pratt' AND prenume = 'Chris'),
 'Peter Quill', 'SECUNDAR', 5000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Thompson' AND prenume = 'Tessa'),
 'Valkyrie', 'CAMEO', 1000000);

-- Avatar
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Saldaña' AND prenume = 'Zoe'),
 'Neytiri', 'PRINCIPAL', 4000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Worthington' AND prenume = 'Sam'),
 'Jake Sully', 'PRINCIPAL', 10000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Weaver' AND prenume = 'Sigourney'),
 'Dr. Grace Augustine', 'SECUNDAR', 4000000);

-- Avatar: The Way Of Water
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar: The Way of Water'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Saldaña' AND prenume = 'Zoe'),
 'Neytiri', 'PRINCIPAL', 8000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar: The Way of Water'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Worthington' AND prenume = 'Sam'),
 'Jake Sully', 'PRINCIPAL', 10000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar: The Way of Water'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Weaver' AND prenume = 'Sigourney'),
 'Kiri', 'SECUNDAR', 4000000);

-- Avatar: Fire and Ash
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar: Fire and Ash'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Saldaña' AND prenume = 'Zoe'),
 'Neytiri', 'PRINCIPAL', 12000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar: Fire and Ash'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Worthington' AND prenume = 'Sam'),
 'Jake Sully', 'PRINCIPAL', 13000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Avatar: Fire and Ash'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Weaver' AND prenume = 'Sigourney'),
 'Kiri', 'SECUNDAR', 4000000);

-- Guardians of the Galaxy Vol. 3
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Saldaña' AND prenume = 'Zoe'),
 'Gamora', 'SECUNDAR', 7000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Pratt' AND prenume = 'Chris'),
 'Peter Quill', 'PRINCIPAL', 15000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Poulter' AND prenume = 'Will'),
 'Adam Warlock', 'SECUNDAR', 600000);

-- Thor: Love and Thunder
INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Thor: Love and Thunder'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Hemsworth' AND prenume = 'Chris'),
 'Thor Odinson', 'PRINCIPAL', 20000000);

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Thor: Love and Thunder'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Thompson' AND prenume = 'Tessa'),
 'Valkyrie', 'SECUNDAR', 3000000
 );

INSERT INTO DISTRIBUTIE(id_film, id_actor, rol, tip_rol, suma_castigata) VALUES
((SELECT id_film FROM FILM WHERE titlu = 'Thor: Love and Thunder'),
 (SELECT id_actor FROM ACTOR WHERE nume = 'Pratt' AND prenume = 'Chris'),
 'Peter Quill', 'CAMEO', 2000000
 );

SELECT * FROM DISTRIBUTIE;

-- RULARE_FILM(#id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare)

-- 1) Oppenheimer - 20 ian 2026 18:00 (promo Hello 2026)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Oppenheimer'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Hello 2026'),
 45, TO_DATE('2026-01-20 18:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 2) Batman Begins - 20 ian 2026 20:00 (SE SUPRAPUNE cu Oppenheimer 18:00-21:00)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Batman Begins'),
 NULL,
 35, TO_DATE('2026-01-20 20:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 3) Avengers: Infinity War - 21 ian 2026 17:30 (promo Execute Order 66)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avengers: Infinity War'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Execute Order 66'),
 40, TO_DATE('2026-01-21 17:30:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 4) Avengers: Endgame - 21 ian 2026 19:00 (SE SUPRAPUNE cu Infinity War 17:30-20:31)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Execute Order 66'),
 40, TO_DATE('2026-01-21 19:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 5) Avatar - 22 ian 2026 16:00 (promo Special Offer)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Special Offer'),
 38, TO_DATE('2026-01-22 16:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 6) Avatar: The Way of Water - 22 ian 2026 17:00 (SE SUPRAPUNE cu Avatar 16:00-18:42)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avatar: The Way of Water'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Special Offer'),
 42, TO_DATE('2026-01-22 17:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 7) Guardians of the Galaxy Vol. 3 - 23 ian 2026 18:30 (promo Special Offer)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Special Offer'),
 37, TO_DATE('2026-01-23 18:30:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 8) Thor: Love and Thunder - 23 ian 2026 19:30 (SE SUPRAPUNE cu GOTG3 18:30-21:00)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Thor: Love and Thunder'),
 NULL,
 33, TO_DATE('2026-01-23 19:30:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 9) Avatar: Fire and Ash - 24 ian 2026 20:00 (promo 20th anniversary discount)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avatar: Fire and Ash'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = '20th anniversary discount'),
 45, TO_DATE('2026-01-24 20:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

 -- 10) The Dark Knight - 10 dec 2025 19:00 (promo Half the price, double the fun)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Half the price, double the fun'),
 39, TO_DATE('2025-12-10 19:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 11) Avatar - 14 dec 2025 16:00 (promo Half the price, double the fun, SE SUPRAPUNE CU Avengers: Endgame ora 18:00-21:01') 
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Half the price, double the fun'),
 36, TO_DATE('2025-12-14 16:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 12) Avengers: Endgame - 14 dec 2025 18:00 (promo Special Offer)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Special Offer'),
 42, TO_DATE('2025-12-14 18:00:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 13) Batman Begins - 15 dec 2025 20:30 (fara promo)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Batman Begins'),
 NULL,
 34, TO_DATE('2025-12-15 20:30:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 14) Guardians of the Galaxy Vol. 3 - 20 dec 2025 18:30 (fara promo)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
 NULL,
 37, TO_DATE('2025-12-20 18:30:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

-- 15) Thor: Love and Thunder - 28 dec 2025 19:30 (promo Special Offer)
INSERT INTO RULARE_FILM(id_rulare, id_film, id_promotie, pret, data_start, limba_audio, limba_subtitrare) VALUES
(RULARE_FILM_SEQ.NEXTVAL,
 (SELECT id_film FROM FILM WHERE titlu = 'Thor: Love and Thunder'),
 (SELECT id_promotie FROM PROMOTIE WHERE denumire = 'Special Offer'),
 33, TO_DATE('2025-12-28 19:30:00','YYYY-MM-DD HH24:MI:SS'),
 'ENG', 'RO');

SELECT * FROM RULARE_FILM;

SELECT * FROM ANGAJAT;

-- ANGAJAT_RULARE(#id_angajat, #id_rulare, ora_sosire, ora_plecare)
-- id_angajat: 1-5 PROIECTIONIST, 6-10 SUPRAVEGHETOR, 11-15 CURATENIE

-- RULARE 1 (Oppenheimer)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (1, 1, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (1, 6, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (1, 11,'PROGRAMAT', NULL, NULL);

-- RULARE 2 (Batman Begins)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (2, 2, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (2, 7, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (2, 12,'PROGRAMAT', NULL, NULL);

-- RULARE 3 (Infinity War)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (3, 3, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (3, 8, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (3, 13, 'PROGRAMAT', NULL, NULL);

-- RULARE 4 (Endgame)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (4, 4, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (4, 9, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (4, 14,'PROGRAMAT', NULL, NULL);

-- RULARE 5 (Avatar)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (5, 5, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (5, 10,'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (5, 15,'PROGRAMAT', NULL, NULL);

-- RULARE 6 (Avatar: The Way of Water)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (6, 1, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (6, 6, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (6, 12,'PROGRAMAT', NULL, NULL);

-- RULARE 7 (GOTG Vol. 3)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (7, 2, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (7, 7, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (7, 13,'PROGRAMAT', NULL, NULL);

-- RULARE 8 (Thor: Love and Thunder)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (8, 3, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (8, 8, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (8, 14,'PROGRAMAT', NULL, NULL);

-- RULARE 9 (Avatar: Fire and Ash)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
 VALUES (9, 4, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare) 
VALUES (9, 9, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (9, 15,'PROGRAMAT', NULL, NULL);

-- RULARE 10 (The Dark Knight)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (10, 5, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (10, 10, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (10, 15,'PROGRAMAT', NULL, NULL);

-- RULARE 11 (Avatar)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (11, 2, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (11, 7, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (11, 12,'PROGRAMAT', NULL, NULL);

-- RULARE 12 (Avengers: Endgame)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (12, 1, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (12, 6, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (12, 11,'PROGRAMAT', NULL, NULL);

-- RULARE 13 (Batman Begins)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (13, 3, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (13, 8, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (13, 13,'PROGRAMAT', NULL, NULL);

-- RULARE 14 (Guardians of the Galaxy Vol. 3)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (14, 4, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (14, 9, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (14, 14,'PROGRAMAT', NULL, NULL);

-- RULARE 15 (Thor: Love and Thunder)
INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (15, 1, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (15, 6, 'PROGRAMAT', NULL, NULL);

INSERT INTO ANGAJAT_RULARE(id_rulare, id_angajat, stare_prezenta, ora_sosire, ora_plecare)
VALUES (15, 11,'PROGRAMAT', NULL, NULL);

SELECT * FROM ANGAJAT_RULARE;

-- BILET(#id_bilet, id_client, data_achizitie, canal_achizitie, tip_plata)
-- BILET_LOC_RULARE(#id_bilet, #id_loc, #id_rulare, data_validare, categorie_tarifare)

-- BILET 1
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(1, TO_DATE('2025-12-08 12:15:00','YYYY-MM-DD HH24:MI:SS'), 'SITE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 25, 10, NULL, 'STUDENT');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 26, 10, NULL, 'STUDENT');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 27, 10, NULL, 'STUDENT');

-- BILET 2
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(2, TO_DATE('2025-12-09 17:40:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'TRANSFER');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 18, 10, NULL, 'INTREG');

-- BILET 3
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(3, TO_DATE('2025-12-11 10:05:00','YYYY-MM-DD HH24:MI:SS'), 'SITE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 160, 12, NULL, 'ELEV');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 161, 12, NULL, 'INTREG');

-- BILET 4
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(4, TO_DATE('2025-12-13 14:20:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 550, 11, NULL, 'INTREG');

-- BILET 5
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(5, TO_DATE('2025-12-14 19:10:00','YYYY-MM-DD HH24:MI:SS'), 'SITE', 'TRANSFER');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 670, 13, NULL, 'SENIOR');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 669, 13, NULL, 'INTREG');

-- -- BILET 6
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(6, TO_DATE('2025-12-19 16:55:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 350, 14, NULL, 'INTREG');

-- -- BILET 7
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(7, TO_DATE('2025-12-27 18:05:00','YYYY-MM-DD HH24:MI:SS'), 'SITE', 'TRANSFER');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 510, 15, NULL, 'COPIL');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 511, 15, NULL, 'INTREG');

-- BILET 8
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(1, TO_DATE('2025-12-10 11:30:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 30, 10, NULL, 'INTREG');

-- BILET 9
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(2, TO_DATE('2025-12-12 13:25:00','YYYY-MM-DD HH24:MI:SS'), 'SITE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 170, 12, NULL, 'STUDENT');

-- BILET 10
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(4, TO_DATE('2025-12-14 12:10:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'TRANSFER');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 560, 11, NULL, 'INTREG');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 561, 11, NULL, 'INTREG');

-- BILET 11
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(3, TO_DATE('2025-12-14 09:10:00','YYYY-MM-DD HH24:MI:SS'), 'SITE', 'TRANSFER');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 690, 13, NULL, 'ELEV');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 689, 13, NULL, 'ELEV');

-- BILET 12
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(5, TO_DATE('2025-12-20 10:50:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'CARD');

INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 356, 14, NULL, 'SENIOR');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 357, 14, NULL, 'SENIOR');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 358, 14, NULL, 'ELEV');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 359, 14, NULL, 'COPIL');

--  BILET 13
INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
(1, TO_DATE('2025-12-05 10:12:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'CARD');
INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
(BILET_SEQ.CURRVAL, 171, 12, NULL, 'STUDENT');

-- validare BILET_LOC_RULARE pentru toate rulările de la o dată < 2 ianuarie 2026

UPDATE BILET_LOC_RULARE blr
SET data_validare =
(
    SELECT rf.data_start + (10/1440)
    FROM RULARE_FILM rf
    WHERE rf.id_rulare = blr.id_rulare
)
WHERE blr.data_validare IS NULL
AND EXISTS
(
    SELECT 1
    FROM RULARE_FILM rf
    WHERE rf.id_rulare = blr.id_rulare
    AND rf.data_start < TO_DATE('2026-01-02 00:00:00','YYYY-MM-DD HH24:MI:SS')
);

SELECT * FROM BILET;
SELECT * FROM BILET_LOC_RULARE;

SELECT c.id_client, f.titlu
FROM BILET_LOC_RULARE blr
JOIN RULARE_FILM rf ON rf.id_rulare = blr.id_rulare
JOIN FILM f ON f.id_film = rf.id_film 
JOIN BILET b ON b.id_bilet = blr.id_bilet
JOIN CLIENT c ON c.id_client = b.id_client
WHERE c.id_client = 3
AND blr.data_validare IS NOT NULL;

SELECT * FROM BILET;
SELECT * FROM BILET_LOC_RULARE;

-- RECENZIE(#id_client, #id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)

-- RECENZIE CLIENT 1 pentru filmul The Dark Knight
INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (1,
        (SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight'),
        TO_DATE('2026-01-01 10:50:00','YYYY-MM-DD HH24:MI:SS'),
        9, 9, 8, 7, 'DA' );

-- RECENZIE CLIENT 2 pentru filmele Avengers: Endgame și The Dark Knight

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (2,
        (SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
        TO_DATE('2026-01-01 13:50:00','YYYY-MM-DD HH24:MI:SS'),
        9, 9, 7, 9, 'DA' );

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (2,
        (SELECT id_film FROM FILM WHERE titlu = 'The Dark Knight'),
        TO_DATE('2026-01-01 14:44:00','YYYY-MM-DD HH24:MI:SS'),
        8, 8, 7, 8, 'DA' );

-- RECENZIE CLIENT 3 pentru filmele Batman Begins și Avengers: Endgame

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (3,
        (SELECT id_film FROM FILM WHERE titlu = 'Batman Begins'),
        TO_DATE('2026-01-01 14:58:00','YYYY-MM-DD HH24:MI:SS'),
        7, 7, 7, 8, 'DA' );

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (3,
        (SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
        TO_DATE('2026-01-01 18:32:00','YYYY-MM-DD HH24:MI:SS'),
        8.75, 9, 8, 9, 'DA' );

-- RECENZIE CLIENT 4 pentru filmul Avatar

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (4,
        (SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
        TO_DATE('2026-01-01 14:25:00','YYYY-MM-DD HH24:MI:SS'),
        8, 8, 7, 10, 'DA' );

-- RECENZIE CLIENT 5 pentru filmele Batman Begins si Guardians of the Galaxy Vol. 3

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (5,
        (SELECT id_film FROM FILM WHERE titlu = 'Batman Begins'),
        TO_DATE('2026-01-01 15:27:00','YYYY-MM-DD HH24:MI:SS'),
        7.5, 7, 8, 8, 'DA' );

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (5,
        (SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
        TO_DATE('2026-01-01 16:04:00','YYYY-MM-DD HH24:MI:SS'),
        9.5, 9, 10, 9, 'DA' );

-- RECENZIE CLIENT 6 pentru filmul Guardians of the Galaxy Vol. 3

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (6,
        (SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
        TO_DATE('2026-01-02 01:04:00','YYYY-MM-DD HH24:MI:SS'),
        9, 9, 9, 9, 'DA' );

-- RECENZIE CLIENT 7 pentru filmul Thor: Love and Thunder

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (7,
        (SELECT id_film FROM FILM WHERE titlu = 'Thor: Love and Thunder'),
        TO_DATE('2026-01-02 01:15:00','YYYY-MM-DD HH24:MI:SS'),
        5, 7, 4, 4, 'NU' );

SELECT * FROM RECENZIE;

-- Simulare PREZENT/ABSENT pentru angajații de la o rulare

-- PREZENT

-- RULARE 10: The Dark Knight (2025-12-10 19:00)
UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-10 18:40:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-10 21:50:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 10 AND id_angajat = 5;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-10 18:45:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-10 21:55:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 10 AND id_angajat = 15;

-- RULARE 11: Avatar (2025-12-14 16:00) - proiecționist + curățenie prezenți
UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-14 15:35:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-14 18:55:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 11 AND id_angajat = 2;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-14 18:45:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-14 19:10:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 11 AND id_angajat = 12;

-- RULARE 11: Avengers Endgame (2025-12-14 18:00) - toți prezenți
UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-14 17:35:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-14 21:20:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 12 AND id_angajat = 1;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-14 17:45:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-14 21:10:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 12 AND id_angajat = 6;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-14 21:05:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-14 21:40:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 12 AND id_angajat = 11;

-- RULARE 13: Batman Begins (2025-12-15 20:30) - supraveghetor prezent
UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-15 20:10:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-15 23:05:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 13 AND id_angajat = 8;

-- RULARE 14: GOTG3 (2025-12-20 18:30) - supraveghetor + curățenie prezenți
UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-20 18:05:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-20 21:15:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 14 AND id_angajat = 9;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-20 21:05:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-20 21:35:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 14 AND id_angajat = 14;

-- RULARE 15: Thor L&T (2025-12-28 19:30) - toți prezenți
UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-28 19:05:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-28 21:45:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 15 AND id_angajat = 1;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-28 19:15:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-28 21:40:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 15 AND id_angajat = 6;

UPDATE ANGAJAT_RULARE
SET stare_prezenta = 'PREZENT',
    ora_sosire = TO_DATE('2025-12-28 21:35:00','YYYY-MM-DD HH24:MI:SS'),
    ora_plecare = TO_DATE('2025-12-28 22:05:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 15 AND id_angajat = 11;

-- ABSENT = rularea s-a terminat și angajatul nu s-a prezentat

UPDATE ANGAJAT_RULARE ar
SET stare_prezenta = 'ABSENT',
    ora_sosire = NULL,
    ora_plecare = NULL
WHERE ar.stare_prezenta = 'PROGRAMAT'
AND ar.ora_sosire IS NULL
AND EXISTS (
    SELECT 1
    FROM RULARE_FILM rf
    JOIN FILM f ON f.id_film = rf.id_film
    WHERE rf.id_rulare = ar.id_rulare
    AND (rf.data_start + (f.durata_minute/1440)) < SYSDATE
  );


COMMIT;

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

-- EXERCIȚIUL 6

-- Formulați în limbaj natural o problemă pe care să o rezolvați 
-- folosind un subprogram stocat independent care să utilizeze 
-- toate cele 3 tipuri de colecții studiate. Apelați subprogramul.

-- Limbaj natural: Să se facă raportul pentru o zi primită ca argument.
-- Pentru fiecare rulare se vor afișa:
-- titlul, ora și prețul
-- numărul de bilete validate pentru fiecare categorie de tarifare
-- (COPIL/ELEV/STUDENT/INTREG/SENIOR)
-- suma încasată pentru acea rulare, aplicându-se promoția și reducerea
-- aferentă categoriei de tarifare (după convenția COPIL = 80%, ELEV = 50%,
-- STUDENT = 30%, SENIOR = 40%, , INTREG = 0%)

CREATE OR REPLACE PROCEDURE raport_zi_rulari (p_zi DATE) IS

    -- VARRAY
    TYPE t_cat_tarifare IS VARRAY(5) OF VARCHAR2(16);
    categ_tarifare t_cat_tarifare := t_cat_tarifare('COPIL', 'ELEV', 'STUDENT', 'INTREG', 'SENIOR');

    TYPE t_reducere_categ IS VARRAY(5) OF NUMBER;
    reducere_categ t_reducere_categ := t_reducere_categ(80, 50, 30, 0, 40);

    -- INDEX BY TABLE
    TYPE t_nr_bilete_validate IS TABLE OF NUMBER INDEX BY VARCHAR2(16);
    nr_bilete_validate t_nr_bilete_validate;

    TYPE t_reduceri_categorii IS TABLE OF NUMBER INDEX BY VARCHAR2(16);
    reduceri_categorii t_reduceri_categorii;

    TYPE record_rulare IS RECORD (
        id_rulare RULARE_FILM.id_rulare%TYPE,
        titlu FILM.titlu%TYPE,
        data_start RULARE_FILM.data_start%TYPE,
        pret_baza RULARE_FILM.pret%TYPE,
        procent_reducere PROMOTIE.procent_reducere%TYPE,
        nr_copil NUMBER,
        nr_elev NUMBER,
        nr_student NUMBER,
        nr_intreg NUMBER,
        nr_senior NUMBER,
        suma_incasata NUMBER(12,2)
    );

    -- NESTED TABLE
    TYPE t_rulari IS TABLE OF record_rulare;
    raport_rulari t_rulari := t_rulari();

    v_total_zi NUMBER(12,2) := 0;
    v_total_bilete NUMBER := 0;

BEGIN

    IF p_zi IS NULL THEN
        RAISE_APPLICATION_ERROR(-20110, 'raport_zi_rulari: ziua primită ca argument nu poate fi NULL');
    END IF;
    -- construire INDEX BY TABLE de reduceri pentru toate categoriile
    FOR i in 1..categ_tarifare.COUNT LOOP
        reduceri_categorii(categ_tarifare(i)) := reducere_categ(i);
    END LOOP;

    FOR rulare IN (
                    SELECT rf.id_rulare, f.titlu, rf.data_start, rf.pret,
                            NVL(p.procent_reducere, 0) AS procent_reducere 
                    FROM RULARE_FILM rf 
                    JOIN FILM f ON f.id_film = rf.id_film
                    LEFT JOIN PROMOTIE p ON p.id_promotie = rf.id_promotie
                    WHERE TRUNC(rf.data_start) = TRUNC(p_zi)
                    ORDER BY rf.data_start 
                ) LOOP

        nr_bilete_validate.DELETE;

        -- determinare numar de bilete validate pt fiecare categorie
        FOR categ IN (
                        SELECT categorie_tarifare, COUNT(*) nr
                        FROM BILET_LOC_RULARE
                        WHERE id_rulare = rulare.id_rulare
                        AND data_validare IS NOT NULL
                        GROUP BY categorie_tarifare
                    ) LOOP
            nr_bilete_validate(categ.categorie_tarifare) := categ.nr;
        END LOOP;

        -- calcul încasare
        DECLARE
            v_rec record_rulare;
            v_suma_incasata NUMBER(12, 2) := 0;
            v_nr NUMBER;
            v_pret_final NUMBER(12, 2);
            
            FUNCTION calcul_nr_bilete(p_categ VARCHAR2) RETURN NUMBER IS
            BEGIN
                IF nr_bilete_validate.EXISTS(p_categ) THEN
                    RETURN nr_bilete_validate(p_categ);
                ELSE
                    RETURN 0;
                END IF;
            END;
            
        BEGIN
            FOR i in 1..categ_tarifare.COUNT LOOP

                v_nr := calcul_nr_bilete(categ_tarifare(i));
                v_pret_final := rulare.pret * (1 - rulare.procent_reducere/100)
                               * (1 - reduceri_categorii(categ_tarifare(i))/100);

                v_suma_incasata := v_suma_incasata + v_pret_final * v_nr;

            END LOOP;

            -- completare RECORD
            v_rec.id_rulare := rulare.id_rulare;
            v_rec.titlu := rulare.titlu;
            v_rec.data_start := rulare.data_start;
            v_rec.pret_baza := rulare.pret;
            v_rec.procent_reducere := rulare.procent_reducere;
            v_rec.suma_incasata := v_suma_incasata;

            v_rec.nr_copil := calcul_nr_bilete('COPIL');
            v_rec.nr_elev := calcul_nr_bilete('ELEV');
            v_rec.nr_student := calcul_nr_bilete('STUDENT');
            v_rec.nr_intreg := calcul_nr_bilete('INTREG');
            v_rec.nr_senior := calcul_nr_bilete('SENIOR');

            -- punere RECORD in NESTED TABLE
            raport_rulari.EXTEND;
            raport_rulari(raport_rulari.LAST) := v_rec;

            v_total_zi := v_total_zi + v_rec.suma_incasata;
            v_total_bilete := v_total_bilete + v_rec.nr_copil + v_rec.nr_elev +
                               v_rec.nr_student + v_rec.nr_intreg + v_rec.nr_senior;

        END;

    END LOOP;

    IF raport_rulari.COUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Nu există rulări în ziua ' || TO_CHAR(p_zi, 'DD.MM.YYYY') || '!');
        RETURN;
    END IF;

    DBMS_OUTPUT.PUT_LINE('------ Raport rulări pentru ziua ' || TO_CHAR(p_zi, 'DD.MM.YYYY') || ' ------');

    FOR i IN 1..raport_rulari.COUNT LOOP
        DBMS_OUTPUT.NEW_LINE;
        DBMS_OUTPUT.PUT_LINE('--- Rularea ' || raport_rulari(i).id_rulare
                            || ' - ' || raport_rulari(i).titlu
                            || ' - ' || TO_CHAR(raport_rulari(i).data_start, 'HH24:MI'));

        DBMS_OUTPUT.PUT_LINE('- pret = ' || raport_rulari(i).pret_baza);
        DBMS_OUTPUT.PUT_LINE('- promo = ' || raport_rulari(i).procent_reducere || '%');
          
        DBMS_OUTPUT.PUT_LINE('--- Bilete validate: ');
        DBMS_OUTPUT.PUT_LINE('- ELEV = ' || raport_rulari(i).nr_elev);
        DBMS_OUTPUT.PUT_LINE('- STUDENT = ' || raport_rulari(i).nr_student);
        DBMS_OUTPUT.PUT_LINE('- INTREG = '  || raport_rulari(i).nr_intreg);
        DBMS_OUTPUT.PUT_LINE('- SENIOR = '  || raport_rulari(i).nr_senior);
        DBMS_OUTPUT.PUT_LINE('- COPIL = ' || raport_rulari(i).nr_copil);

        DBMS_OUTPUT.PUT_LINE('Încasare rulare (dupa promoție și reducere categorie): ' || raport_rulari(i).suma_incasata);

    END LOOP;
    DBMS_OUTPUT.NEW_LINE;
    DBMS_OUTPUT.PUT_LINE('-------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('TOTAL bilete validate (zi): ' || v_total_bilete);
    DBMS_OUTPUT.PUT_LINE('TOTAL încasare (zi): ' || v_total_zi);
END raport_zi_rulari;
/

-- apel zi nulă
BEGIN 
    raport_zi_rulari(NULL);
END;
/
-- apel zi făra rulări
BEGIN 
    raport_zi_rulari(TO_DATE('2026-01-07','YYYY-MM-DD'));
END;
/
-- apel zi cu rulări
BEGIN 
    raport_zi_rulari(TO_DATE('2025-12-14','YYYY-MM-DD'));
END;
/

-- EXERCIȚIUL 7 

-- Formulați în limbaj natural o problemă pe care să o rezolvați folosind un 
-- subprogram stocat independent care să utilizeze 2 tipuri diferite de cursoare 
-- studiate, unul dintre acestea fiind cursor parametrizat, dependent de 
-- celălalt cursor. Apelați subprogramul.

-- Limbaj natural: Pentru fiecare film să se afișeze:
-- titlul și nota IMDb
-- numărul de recenzii și media notelor (generală/actorie/poveste/efecte)
-- Clientul/Clienții care au vizionat filmul de cele mai multe ori (pe baza validării
-- biletelor in BILETE_LOC_RULARE)

CREATE OR REPLACE PROCEDURE raport_filme IS
    -- CURSOR EXPLICIT PARAMETRTIZAT = statistici recenzii film

    CURSOR c_medii_note_recenzii(p_id_film FILM.id_film%TYPE) IS
        SELECT 
            COUNT(*) nr_recenzii,
            AVG(nota_generala) medie_generala,
            AVG(nota_actorie) medie_actorie,
            AVG(nota_poveste) medie_poveste,
            AVG(nota_efecte) medie_efecte
        FROM RECENZIE
        WHERE id_film = p_id_film;

    -- CURSOR EXPLICIT PARAMETRTIZAT = numărul maxim de vizionări pentru un film

    CURSOR c_max_vizionari(p_id_film FILM.id_film%TYPE) IS
        SELECT MAX(nr_viz) max_viz
        FROM (
            SELECT b.id_client, COUNT(DISTINCT b.id_bilet) nr_viz
            FROM RULARE_FILM rf
            JOIN BILET_LOC_RULARE blr ON blr.id_rulare = rf.id_rulare
            JOIN BILET b ON b.id_bilet = blr.id_bilet
            WHERE rf.id_film = p_id_film
            AND blr.data_validare IS NOT NULL
            GROUP BY b.id_client
        );

    -- CURSOR EXPLICIT PARAMETRTIZAT = toți clienții cu număr maxim de vizionări pentru un film
    CURSOR c_clienti_max_viz(p_id_film FILM.id_film%TYPE, p_nr_max_viz NUMBER) IS
        SELECT c.id_client, c.nume, c.prenume, COUNT(DISTINCT b.id_bilet) nr_vizionari
        FROM RULARE_FILM rf
        JOIN BILET_LOC_RULARE blr ON blr.id_rulare = rf.id_rulare
        JOIN BILET b ON b.id_bilet = blr.id_bilet
        JOIN CLIENT c ON c.id_client = b.id_client
        WHERE rf.id_film = p_id_film
        AND blr.data_validare IS NOT NULL
        GROUP BY c.id_client, c.nume, c.prenume
        HAVING COUNT(DISTINCT b.id_bilet) = p_nr_max_viz
        ORDER BY c.nume, c.prenume;

    v_nr_recenzii NUMBER;
    v_medie_generala NUMBER;
    v_medie_actorie NUMBER;
    v_medie_poveste NUMBER;
    v_medie_efecte NUMBER;

    v_nr_max_viz NUMBER;
BEGIN

    DBMS_OUTPUT.PUT_LINE('--------------------- Raport filme ---------------------');

    -- CURSOR IMPLICIT = filme

    FOR f IN (SELECT id_film, titlu, nota_imdb FROM FILM ORDER BY titlu) LOOP
        DBMS_OUTPUT.NEW_LINE;
        DBMS_OUTPUT.PUT_LINE('--- ' || f.titlu);
        DBMS_OUTPUT.NEW_LINE;
        DBMS_OUTPUT.PUT_LINE('- nota IMDb = ' || NVL(TO_CHAR(f.nota_imdb), 'N/A') );

        -- mediile notelor din recenzii

        v_nr_recenzii := 0;
        v_medie_generala := NULL;
        v_medie_actorie := NULL;
        v_medie_poveste := NULL;
        v_medie_efecte := NULL;

        OPEN c_medii_note_recenzii(f.id_film);
        FETCH c_medii_note_recenzii INTO v_nr_recenzii, v_medie_generala, 
                                    v_medie_actorie, v_medie_poveste, v_medie_efecte;
        CLOSE c_medii_note_recenzii;

        DBMS_OUTPUT.PUT_LINE('- nr recenzii: ' || v_nr_recenzii);
        DBMS_OUTPUT.NEW_LINE;
        IF v_nr_recenzii = 0 THEN
            DBMS_OUTPUT.PUT_LINE('-- medii note: N/A (fara recenzii)');
        ELSE
            DBMS_OUTPUT.PUT_LINE('-- medii note:');
            DBMS_OUTPUT.PUT_LINE('- nota generala = ' || ROUND(v_medie_generala, 2));
            DBMS_OUTPUT.PUT_LINE('- nota actorie = ' || ROUND(v_medie_actorie, 2));
            DBMS_OUTPUT.PUT_LINE('- nota poveste = ' || ROUND(v_medie_poveste, 2));
            DBMS_OUTPUT.PUT_LINE('- nota efecte = ' || ROUND(v_medie_efecte, 2));
        END IF;

        DBMS_OUTPUT.NEW_LINE;

        -- clienții care au vizionat filmul de cele mai multe ori

        OPEN c_max_vizionari(f.id_film);
        FETCH c_max_vizionari INTO v_nr_max_viz;
        CLOSE c_max_vizionari;

        IF v_nr_max_viz IS NULL THEN
            DBMS_OUTPUT.PUT_LINE('-- top spectatori: N/A (nu există vizionări validate)');
        ELSE
            DBMS_OUTPUT.PUT_LINE('-- top spectatori (vizionari = ' || v_nr_max_viz || '):');
            FOR c IN c_clienti_max_viz(f.id_film, v_nr_max_viz) LOOP
                DBMS_OUTPUT.PUT_LINE('- ' || c.nume || ' ' || c.prenume || ' (id_client = ' || c.id_client || ')');
            END LOOP;
        END IF;
        
        DBMS_OUTPUT.NEW_LINE;
        DBMS_OUTPUT.PUT_LINE('--------------------------------------------------------');

    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        IF c_medii_note_recenzii%ISOPEN THEN 
            CLOSE c_medii_note_recenzii; 
        END IF;

        IF c_max_vizionari%ISOPEN THEN 
            CLOSE c_max_vizionari; 
        END IF;

    RAISE_APPLICATION_ERROR(-20111, 'raport_filme: ' || SQLERRM);

END raport_filme;
/

BEGIN 
    raport_filme;
END;
/

-- EXERCIȚIUL 8

-- Formulați în limbaj natural o problemă pe care să o rezolvați folosind un 
-- subprogram stocat independent de tip funcție care să utilizeze într-o singură 
-- comandă SQL 3 dintre tabelele create. Tratați toate excepțiile care pot apărea, 
-- incluzând excepțiile predefinite NO_DATA_FOUND și TOO_MANY_ROWS. Apelați 
-- subprogramul astfel încât să evidențiați toate cazurile tratate.

-- Limbaj natural: Pentru un client identificat prin email și o rulare identificată
-- prin id_rulare, să se determine câte locuri are asociate biletul cumpărat de client
-- pentru acea rulare.

CREATE OR REPLACE FUNCTION nr_locuri_asoc_bilet(p_email_client CLIENT.email%TYPE, 
                                                p_id_rulare RULARE_FILM.id_rulare%TYPE) RETURN NUMBER iS
                                        
    v_nr_locuri NUMBER;
    
    v_err NUMBER;
BEGIN

    IF p_email_client IS NULL THEN
        RAISE_APPLICATION_ERROR(-20120, 'nr_locuri_asoc_bilet: email client nu poate fi NULL');
    END IF;

    IF p_id_rulare IS NULL THEN
        RAISE_APPLICATION_ERROR(-20121, 'nr_locuri_asoc_bilet: id_rulare nu poate fi NULL');
    END IF;

    -- v_nr_locuri := TO_NUMBER(p_email_client); -- PENTRU VALUE_ERROR

    -- verificare existență client cu email-ul p_email_clinet
    BEGIN
        SELECT 1 INTO v_err
        FROM CLIENT
        WHERE email = p_email_client;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20122, 'nr_locuri_asoc_bilet: nu există client cu email-ul ' || p_email_client);
    END;

    -- verificare existență rulare cu id-ul p_id_rulare
    BEGIN
        SELECT 1 INTO v_err
        FROM RULARE_FILM
        WHERE id_rulare = p_id_rulare;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20123, 'nr_locuri_asoc_bilet: nu există rulare cu id-ul ' || p_id_rulare);
    END;

    -- determinare număr de locuri
    SELECT COUNT(blr.id_loc) INTO v_nr_locuri
    FROM CLIENT c
    JOIN BILET b ON b.id_client = c.id_client
    JOIN BILET_LOC_RULARE blr ON blr.id_bilet = b.id_bilet
    WHERE c.email = p_email_client
    AND blr.id_rulare = p_id_rulare
    GROUP BY b.id_bilet;

    RETURN v_nr_locuri;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20124, 'nr_locuri_asoc_bilet (NO_DATA_FOUND): clientul cu email-ul ' || p_email_client ||
            ' nu are niciun loc asociat (nu există bilet cu locuri) pentru rularea cu id-ul ' || p_id_rulare);

    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20125, 'nr_locuri_asoc_bilet (TOO_MANY_ROWS): există mai multe bilete pentru clientul cu email-ul ' 
                                        || p_email_client || ' la rularea cu id-ul ' || p_id_rulare);

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20200 AND -20000 THEN
            RAISE; 
        ELSE
            RAISE_APPLICATION_ERROR(-20127, 'nr_locuri_asoc_bilet eroare neașteptată: ' || SQLERRM);
        END IF;
END nr_locuri_asoc_bilet;
/

-- SELECT id_bilet,COUNT(*) FROM BILET_LOC_RULARE GROUP BY id_bilet;

-- SELECT * FROM CLIENT;

-- Apelare care funcționează
BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul dan_mihalcea@yahoo.com are ' || 
    nr_locuri_asoc_bilet('dan_mihalcea@yahoo.com', 12) || ' locuri la rularea cu id-ul 12');
END;
/

-- email NULL
BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul - are ' || 
    nr_locuri_asoc_bilet(NULL, 10) || ' locuri la rularea cu id-ul 10');
END;
/
-- id_rulare NULL

BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul sorinamolnar@gmail.com are ' || 
    nr_locuri_asoc_bilet('sorinamolnar@gmail.com', NULL) || ' locuri la rularea cu id-ul -');
END;
/

-- email inexistent

BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul test@test.com are ' || 
    nr_locuri_asoc_bilet('test@test.com', 12) || ' locuri la rularea cu id-ul test@test.com');
END;
/
-- rulare inexistentă

BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul dan_mihalcea@yahoo.com are ' || 
    nr_locuri_asoc_bilet('dan_mihalcea@yahoo.com', 272) || ' locuri la rularea cu id-ul 272');
END;
/

-- NO_DATA_FOUND
BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul pinteaf@outlook.com are ' || 
    nr_locuri_asoc_bilet('pinteaf@outlook.com', 3) || ' locuri la rularea cu id-ul 3');
END;
/

-- TOO_MANY_ROWS
BEGIN
    DBMS_OUTPUT.PUT_LINE('Clientul cu email-ul sorinamolnar@gmail.com are ' || 
    nr_locuri_asoc_bilet('sorinamolnar@gmail.com', 10) || ' locuri la rularea cu id-ul 10');
END;
/


-- EXERCIȚIUL 9

-- 9. Formulați în limbaj natural o problemă pe care să o rezolvați folosind 
-- un subprogram stocat independent de tip procedură care să aibă minim 2 
-- parametri și să utilizeze într-o singură comandă SQL 5 dintre tabelele create.
-- Definiți minim 2 excepții proprii, altele decât cele predefinite la nivel de sistem. 
-- Apelați subprogramul astfel încât să evidențiați toate cazurile definite și tratate.

-- Limbaj natural: Pentru o promoție identificată prin denumire, să se afișeze
-- un raport cu clienții care au beneficiat de promoție (au cumpărat bilete
-- pentru rulări la care este aplicată promoția și au locuri validate <=> data validare nenulă). Acesta va include:
-- numele, id-ul și email-ul clientului
-- număr de bilete, număr de locuri, număr de rulări și numărul de filme la care au folosit promoția
-- prețul total fără promoție și fără reducerea de categorie, totalul plătit după aplicarea acestora și economisirea totală
-- Reducerile aferente categoriei de tarifare vor fi: COPIL = 80%, ELEV = 50%,
-- STUDENT = 30%, SENIOR = 40%, INTREG = 0%.
-- Se va primi ca parametru și un prag minim de economisire pentru a lua clientul în calcul.

CREATE OR REPLACE PROCEDURE raport_promotie_clienti(p_denumire_promotie PROMOTIE.denumire%TYPE,
                                                    p_prag_min_economisire NUMBER DEFAULT 0) IS
    v_id_promotie PROMOTIE.id_promotie%TYPE;
    v_proc_reducere PROMOTIE.procent_reducere%TYPE;
    v_nr_utilizari_prom NUMBER;
    v_nr_clienti_af NUMBER := 0;

    e_promotie_inexistenta  EXCEPTION;
    e_promotie_fara_utilizari EXCEPTION;
    e_prag_null EXCEPTION;
    e_prag_negativ EXCEPTION;

BEGIN
    IF p_denumire_promotie IS NULL THEN
        RAISE_APPLICATION_ERROR(-20130, 'raport_promotie_clienti: denumirea promoției nu poate fi NULL');
    END IF;

    IF p_prag_min_economisire IS NULL THEN
        RAISE e_prag_null;
    END IF;

    IF p_prag_min_economisire < 0 THEN
        RAISE e_prag_negativ;
    END IF;

    -- verificare existență promoție
    BEGIN
        SELECT id_promotie, procent_reducere
        INTO v_id_promotie, v_proc_reducere
        FROM PROMOTIE
        WHERE denumire = p_denumire_promotie;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_promotie_inexistenta;
    END;

    -- verificare utilizare promoție
    SELECT COUNT(*)
    INTO v_nr_utilizari_prom
    FROM RULARE_FILM rf
    JOIN BILET_LOC_RULARE blr ON blr.id_rulare = rf.id_rulare
    WHERE rf.id_promotie = v_id_promotie
    AND blr.data_validare IS NOT NULL;

    IF v_nr_utilizari_prom = 0 THEN
        RAISE e_promotie_fara_utilizari;
    END IF;

    DBMS_OUTPUT.PUT_LINE('------ Raport utilizare promoție - ' || p_denumire_promotie || ' ------');
    DBMS_OUTPUT.PUT_LINE('- reducere promoție: ' || v_proc_reducere || '%');
    DBMS_OUTPUT.PUT_LINE('- prag minim economisire: ' || p_prag_min_economisire);

    FOR r IN (
        SELECT
            c.id_client, c.nume, c.prenume, c.email,
            COUNT(*) nr_locuri,
            COUNT(DISTINCT b.id_bilet) nr_bilete,
            COUNT(DISTINCT rf.id_rulare) nr_rulari,
            COUNT(DISTINCT f.id_film) nr_filme,
            SUM(rf.pret) total_fara_reduceri,
            SUM(rf.pret * (1 - v_proc_reducere/100) * (1 - CASE blr.categorie_tarifare
                                                                WHEN 'COPIL' THEN 0.80
                                                                WHEN 'ELEV' THEN 0.50
                                                                WHEN 'STUDENT' THEN 0.30
                                                                WHEN 'SENIOR' THEN 0.40
                                                                WHEN 'INTREG' THEN 0
                                                            ELSE 0
                                                            END)) AS total_platit
            FROM PROMOTIE p
            JOIN RULARE_FILM rf ON rf.id_promotie = p.id_promotie
            JOIN FILM f ON f.id_film = rf.id_film
            JOIN BILET_LOC_RULARE blr ON blr.id_rulare = rf.id_rulare
            JOIN BILET b ON b.id_bilet = blr.id_bilet
            JOIN CLIENT c ON c.id_client = b.id_client
            WHERE p.id_promotie = v_id_promotie
            AND blr.data_validare IS NOT NULL
            GROUP BY c.id_client, c.nume, c.prenume, c.email
            HAVING ( SUM(rf.pret) -  
                    SUM(rf.pret * (1 - v_proc_reducere/100) * (1 - CASE blr.categorie_tarifare
                                                                    WHEN 'COPIL' THEN 0.80
                                                                    WHEN 'ELEV' THEN 0.50
                                                                    WHEN 'STUDENT' THEN 0.30
                                                                    WHEN 'SENIOR' THEN 0.40
                                                                    WHEN 'INTREG' THEN 0
                                                                ELSE 0
                                                                END))) >= p_prag_min_economisire
            ORDER BY total_platit DESC) LOOP
        DBMS_OUTPUT.NEW_LINE;
        DBMS_OUTPUT.PUT_LINE('-- ' || r.nume || ' ' || r.prenume || ' (id_client = ' || r.id_client || ')');
        DBMS_OUTPUT.PUT_LINE('- email: ' || r.email);
        DBMS_OUTPUT.PUT_LINE('- număr bilete: ' || r.nr_bilete);
        DBMS_OUTPUT.PUT_LINE('- număr locuri: ' || r.nr_locuri);
        DBMS_OUTPUT.PUT_LINE('- număr rulări: ' || r.nr_rulari);
        DBMS_OUTPUT.PUT_LINE('- număr filme: ' || r.nr_filme);
        DBMS_OUTPUT.PUT_LINE('- total (fără promoție și fără reducere categorie): ' || r.total_fara_reduceri);
        DBMS_OUTPUT.PUT_LINE('- total plătit (după promoție + reduceri categorie): ' || r.total_platit);
        DBMS_OUTPUT.PUT_LINE('- economisire totală : ' ||  TO_CHAR(r.total_fara_reduceri - r.total_platit));

        v_nr_clienti_af := v_nr_clienti_af + 1;
    END LOOP;

    IF v_nr_clienti_af = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Niciun client nu atinge pragul!');
    END IF;

EXCEPTION
    WHEN e_prag_null THEN
        RAISE_APPLICATION_ERROR(-20131, 'raport_promotie_clienti: p_prag_min_economisire trebuie să fie nenul');

    WHEN e_prag_negativ THEN
        RAISE_APPLICATION_ERROR(-20132, 'raport_promotie_clienti: p_prag_min_economisire trebuie să fie >= 0');

    WHEN e_promotie_inexistenta THEN
        RAISE_APPLICATION_ERROR(-20133,'raport_promotie_clienti: nu există promoția cu denumirea ' || p_denumire_promotie);

    WHEN e_promotie_fara_utilizari THEN
        RAISE_APPLICATION_ERROR(-20134, 'raport_promotie_clienti: promoția cu denumirea ' || p_denumire_promotie ||
                                ' nu are bilete/locuri asociate');
WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20200 AND -20000 THEN
        RAISE;
    ELSE
        RAISE_APPLICATION_ERROR(-20135, 'raport_promotie_clienti eroare neașteptată: ' || SQLERRM);
    END IF;

END raport_promotie_clienti;
/


-- Apeluri care funcționează
BEGIN
    raport_promotie_clienti('Half the price, double the fun', 10);
END;
/


BEGIN
    raport_promotie_clienti('Half the price, double the fun', 80);
END;
/

BEGIN
    raport_promotie_clienti('Special Offer', 10);
END;
/

-- Apel care nu are clienți care depășesc pragul

BEGIN
    raport_promotie_clienti('Half the price, double the fun', 800);
END;
/
-- denumire promoție NULL

BEGIN
    raport_promotie_clienti(NULL, 10);
END;
/

-- pragul minim de economisre NULL sau < 0

BEGIN
    raport_promotie_clienti('Special Offer', NULL);
END;
/

BEGIN
    raport_promotie_clienti('Special Offer', -3);
END;
/
-- promoție inexistentă

BEGIN
    raport_promotie_clienti('abc', 10);
END;
/

-- promoție fără utilizări

BEGIN
    raport_promotie_clienti('Back to school', 10);
END;
/


SELECT * FROM PROMOTIE;
COMMIT;

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

-- EXERCIȚIUL 10
-- Definiți un trigger de tip LMD la nivel de comandă. Declanșați trigger-ul.

-- RULARE_FILM
-- Nu se permite modificarea datei de start a unei rulări
-- Prețul unei rulări se poate modifica doar între 08:00 și 22:00.

CREATE OR REPLACE TRIGGER trigger_update_rulare_film
BEFORE UPDATE ON RULARE_FILM
BEGIN
  -- data_start nu se poate modifica niciodată
  IF UPDATING('data_start') THEN
        RAISE_APPLICATION_ERROR(-20200,'trigger_update_rulare_film: Nu se permite modificarea datei de start a unei rulări!');
  END IF;

  -- prețul se poate modifica doar în intervalul orar 08:00 - 21:59
  IF UPDATING('pret') THEN
    IF TO_NUMBER(TO_CHAR(SYSDATE,'HH24')) NOT BETWEEN 8 AND 21 THEN
      RAISE_APPLICATION_ERROR(-20201, 'Prețul unei rulări se poate modifica doar între 08:00 și 21:59 (ora curentă: ' || TO_CHAR(SYSDATE,'HH24:MI:SS')||').');
    END IF;
  END IF;
END;
/

-- DECLANȘARE TRIGGER

-- update data_start
UPDATE RULARE_FILM
SET data_start = TO_DATE('2026-01-01 14:00:00','YYYY-MM-DD HH24:MI:SS')
WHERE id_rulare = 1;

-- update preț
UPDATE RULARE_FILM
SET pret = 100
WHERE id_rulare = 1;


-- EXERCIȚIUL 11
-- Definiți un trigger de tip LMD la nivel de linie. Declanșați trigger-ul.

-- RECENZIE (trigger deja creat mai sus) 
-- Un client nu poate lăsa o recenzie dacă nu a văzut filmul (nu a participat la o rulare a sa)
-- RULARE_FILM.data_start <= RECENZIE.data_recenzie

CREATE OR REPLACE TRIGGER trigger_recenzie_bilet_vizionare
BEFORE INSERT OR UPDATE OF id_client, id_film, data_recenzie ON RECENZIE
FOR EACH ROW
DECLARE
    v_nr_rulari_vizionate NUMBER;
BEGIN

    IF :NEW.data_recenzie IS NULL THEN
        :NEW.data_recenzie := SYSDATE;
    END IF;

    IF :NEW.data_recenzie > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20040, 'RECENZIE: data recenziei nu poate fi în viitor!');
    END IF;

    SELECT COUNT(*) INTO v_nr_rulari_vizionate
    FROM BILET b
    JOIN BILET_LOC_RULARE blr ON b.id_bilet = blr.id_bilet
    JOIN RULARE_FILM rf ON rf.id_rulare = blr.id_rulare
    WHERE b.id_client = :NEW.id_client
    AND rf.id_film = :NEW.id_film
    AND blr.data_validare IS NOT NULL AND blr.data_validare <= :NEW.data_recenzie
    AND rf.data_start <= :NEW.data_recenzie;

    IF v_nr_rulari_vizionate = 0 THEN
        RAISE_APPLICATION_ERROR(-20041, 'RECENZIE: o recenzie poate fi lăsată doar dacă clientul a participat la o vizionare a filmului înainte de a lăsa recenzia');
    END IF;

END;
/

-- DECLANȘARE TRIGGER
/*
SELECT c.id_client, f.titlu
FROM BILET_LOC_RULARE blr
JOIN RULARE_FILM rf ON rf.id_rulare = blr.id_rulare
JOIN FILM f ON f.id_film = rf.id_film 
JOIN BILET b ON b.id_bilet = blr.id_bilet
JOIN CLIENT c ON c.id_client = b.id_client
WHERE c.id_client = 1
AND blr.data_validare IS NOT NULL;
*/

-- Cazul 1: data recenzie în viitor

-- adăugare recenzie a clientului cu id-ul 1 pentru filmul Avengers: Endgame
-- (nu există în acest moment în BD); cu o dată validă ar merge inserarea

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (1,
        (SELECT id_film FROM FILM WHERE titlu = 'Avengers: Endgame'),
        TO_DATE('2027-01-01 10:50:00','YYYY-MM-DD HH24:MI:SS'),
        7.75, 8, 8, 7, 'DA' );

-- Cazul 2:
-- Clientul cu id-ul 1 a văzut doar filmele The Dark Knight și Avengers: Endgame 
-- => doar lor le poate lăsa recenzie
-- Dacă incercăm o recenzie pentru alt film nu o să funcționeze

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (1,
        (SELECT id_film FROM FILM WHERE titlu = 'Avatar'),
        TO_DATE('2026-01-01 17:50:00','YYYY-MM-DD HH24:MI:SS'),
        9, 9, 8, 10, 'DA' );

-- Cazul 3:

-- inserare noua in BILET ȘI BILET_LOC_RULARE (nevalidată)
BEGIN
    INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata) VALUES
    (1, TO_DATE('2025-12-03 10:50:00','YYYY-MM-DD HH24:MI:SS'), 'APLICATIE', 'CARD');

    INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare) VALUES
    (BILET_SEQ.CURRVAL, 360, 14, NULL, 'ELEV');
END;
/

-- Acum clientul cu id-ul 1 are o înregistrare in BILET_LOC_RULARE pentru o rulare
-- a filmului Guardians of the Galaxy Vol. 3, dar nu este validată => nu se poate lăsa recenzie
-- filmului Guardians of the Galaxy Vol. 3

INSERT INTO RECENZIE(id_client, id_film, data_recenzie, nota_generala, nota_actorie, nota_poveste, nota_efecte, recomandare)
VALUES (1,
        (SELECT id_film FROM FILM WHERE titlu = 'Guardians of the Galaxy Vol. 3'),
        TO_DATE('2026-01-02 13:50:00','YYYY-MM-DD HH24:MI:SS'),
        9, 7, 8, 9, 'DA' );


-- EXERCIȚIUL 12
-- Definiți un trigger de tip LDD. Declanșați trigger-ul.

-- Trigger pentru afișarea la output a informațiilor legate de 
-- un CREATE/DROP/ALTER efectuat asupra tabelului BILET_LOC_RULARE

CREATE OR REPLACE TRIGGER trigger_ldd_blr
AFTER CREATE OR DROP OR ALTER ON SCHEMA 
BEGIN 
    IF SYS.DICTIONARY_OBJ_NAME = 'BILET_LOC_RULARE' AND SYS.DICTIONARY_OBJ_TYPE = 'TABLE' THEN
        DBMS_OUTPUT.PUT_LINE('Utilizator login: ' || SYS.LOGIN_USER);
        DBMS_OUTPUT.PUT_LINE('Nume bază de date: ' || SYS.DATABASE_NAME);
        DBMS_OUTPUT.PUT_LINE('Acțiune: ' ||  SYS.SYSEVENT);
        DBMS_OUTPUT.PUT_LINE('Tabel: ' ||  SYS.DICTIONARY_OBJ_NAME);
        DBMS_OUTPUT.PUT_LINE('Data: ' ||  TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    END IF;
END;
/


-- DECLANȘARE TRIGGER
ALTER TABLE BILET_LOC_RULARE ADD test NUMBER;
ALTER TABLE BILET_LOC_RULARE DROP COLUMN test;

-- nu va afișa informația din trigger (afișare doar pentru BILET_LOC_RULARE)
ALTER TABLE FILM ADD test NUMBER;
ALTER TABLE FILM DROP COLUMN test;

COMMIT;

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- EXERCIȚIUL 13
-- 13. Formulați în limbaj natural o problemă pe care să o rezolvați folosind 
-- un pachet care să includă tipuri de date complexe și obiecte necesare unui 
-- flux de acțiuni integrate, specifice bazei de date definite (minim 2 tipuri 
-- de date, minim 2 funcții, minim 2 proceduri).

-- Limbaj natural: Să se creeze un pachet pentru fluxul de vânzare de bilete al cinematografului.
-- Acesta va gestiona cumpărarea, calculul prețului, afișarea și validarea/anularea biletelor.
-- Afișarea biletului presupune atât informații legate de bilet, cât și despre 
-- locurile asociate biletului in BILET_LOC_RULARE

CREATE OR REPLACE PACKAGE pkg_ticketing_cinema IS

    -- lista de locuri
    TYPE t_lista_locuri IS TABLE OF LOC.id_loc%TYPE;

    -- lista de categorii de pe un bilet
    TYPE t_categ IS TABLE OF BILET_LOC_RULARE.categorie_tarifare%TYPE INDEX BY PLS_INTEGER;
    
    -- reducerile asociate categoriior 
    TYPE t_reduceri_categ IS TABLE OF NUMBER INDEX BY VARCHAR2(16);

    -- funcții

    -- obținerea reducerii asociate unei categorii de tarifare, dacă aceasta există
    FUNCTION get_reducere_categ(p_categorie_tarifare BILET_LOC_RULARE.categorie_tarifare%TYPE,
                                p_reduceri_categ t_reduceri_categ ) RETURN NUMBER;

    -- calcularea prețului final al unui loc în urma aplicării reducerii date 
    -- de categoria de tarifare și a promoției
    FUNCTION pret_final_loc(p_id_rulare RULARE_FILM.id_rulare%TYPE,
                            p_categorie_tarifare BILET_LOC_RULARE.categorie_tarifare%TYPE,
                            p_reduceri_categ t_reduceri_categ) RETURN NUMBER;

    -- calcularea prețului total a biletului (prețul tuturor locurilor)
    FUNCTION calc_total_locuri(p_id_rulare RULARE_FILM.id_rulare%TYPE,
                        p_lista_locuri t_lista_locuri,
                        p_categorii t_categ,
                        p_reduceri_categ t_reduceri_categ) RETURN NUMBER;

    -- proceduri

    -- afișare bilet 
    PROCEDURE afisare_bilet(p_id_bilet BILET.id_bilet%TYPE);
    
    -- cumpărare bilet și inserare locuri
    PROCEDURE cumparare_bilet(p_email_client CLIENT.email%TYPE,
                            p_id_rulare RULARE_FILM.id_rulare%TYPE,
                            p_lista_locuri t_lista_locuri,
                            p_categorii t_categ,
                            p_reduceri_categ t_reduceri_categ,
                            p_canal_achizitie BILET.canal_achizitie%TYPE,
                            p_tip_plata BILET.tip_plata%TYPE,
                            rez_id_bilet OUT BILET.id_bilet%TYPE,
                            rez_total_platit OUT NUMBER);

    -- anulare bilet (ștergerea înregistrărilor din BILET și BILET_LOC_RULARE asociate, dacă nu există locuri validate)
    PROCEDURE anulare_bilet(p_id_bilet BILET.id_bilet%TYPE);

    -- validarea tuturor locurilor nevalidate de pe un bilet
    PROCEDURE validare_bilet(p_id_bilet BILET.id_bilet%TYPE);

    -- excepții
    e_lista_goala_locuri EXCEPTION;
    e_categorie_lipsa_pozitie EXCEPTION;
    e_categorie_invalida EXCEPTION;
    e_client_inexistent EXCEPTION;
    e_rulare_inexistenta EXCEPTION;
    e_loc_inexistent EXCEPTION;
    e_locuri_din_sali_diferite EXCEPTION;
    e_rulare_are_alta_sala EXCEPTION;
    e_loc_ocupat EXCEPTION;
    e_bilet_inexistent EXCEPTION;
    e_bilet_deja_validat EXCEPTION;
    e_reducere_inexistenta EXCEPTION;
    e_reducere_invalida EXCEPTION;

END pkg_ticketing_cinema;
/

CREATE OR REPLACE PACKAGE BODY pkg_ticketing_cinema IS

    -- obținerea reducerii asociate unei categorii de tarifare, dacă aceasta există
    FUNCTION get_reducere_categ(p_categorie_tarifare BILET_LOC_RULARE.categorie_tarifare%TYPE,
                            p_reduceri_categ t_reduceri_categ ) RETURN NUMBER iS

        v_categ_tarifare BILET_LOC_RULARE.categorie_tarifare%TYPE := UPPER(p_categorie_tarifare);
        v_reduceri_categ NUMBER(6);
    BEGIN

        IF v_categ_tarifare IS NULL OR v_categ_tarifare NOT IN ('COPIL','ELEV','STUDENT','INTREG','SENIOR') THEN
            RAISE e_categorie_invalida;
        END IF;

        IF v_categ_tarifare IS NULL OR NOT p_reduceri_categ.EXISTS(v_categ_tarifare) THEN
            RAISE e_reducere_inexistenta;
        END IF;

        v_reduceri_categ := p_reduceri_categ(v_categ_tarifare);

        IF v_categ_tarifare IS NULL OR v_reduceri_categ < 0 OR v_reduceri_categ > 100 THEN
            RAISE e_reducere_invalida;
        END IF;

        RETURN v_reduceri_categ;

    END get_reducere_categ;

    -- calcularea prețului final al unui loc în urma aplicării reducerii date 
    -- de categoria de tarifare și a promoției
    FUNCTION pret_final_loc(p_id_rulare RULARE_FILM.id_rulare%TYPE,
                            p_categorie_tarifare BILET_LOC_RULARE.categorie_tarifare%TYPE,
                            p_reduceri_categ t_reduceri_categ) RETURN NUMBER IS

        v_pret_baza RULARE_FILM.pret%TYPE;
        v_proc_reducere_promotie PROMOTIE.procent_reducere%TYPE;
        v_reduceri_categ_categ NUMBER;

    BEGIN
        SELECT rf.pret, NVL(p.procent_reducere, 0) INTO v_pret_baza, v_proc_reducere_promotie
        FROM RULARE_FILM rf
        LEFT JOIN PROMOTIE p ON p.id_promotie = rf.id_promotie
        WHERE rf.id_rulare = p_id_rulare;

        v_reduceri_categ_categ := get_reducere_categ(p_categorie_tarifare, p_reduceri_categ);

        RETURN v_pret_baza * (1 - v_proc_reducere_promotie/100) * (1 - v_reduceri_categ_categ/100); 

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_rulare_inexistenta;
        
    END pret_final_loc;

    -- calcularea prețului total a biletului (prețul tuturor locurilor)

    FUNCTION calc_total_locuri(p_id_rulare RULARE_FILM.id_rulare%TYPE,
                                p_lista_locuri t_lista_locuri,
                                p_categorii t_categ,
                                p_reduceri_categ t_reduceri_categ) RETURN NUMBER IS
        v_suma_totala NUMBER := 0;
        v_idx PLS_INTEGER;
    BEGIN
        IF p_lista_locuri IS NULL OR p_lista_locuri.COUNT = 0 THEN
            RAISE e_lista_goala_locuri;
        END IF;

        v_idx := p_lista_locuri.FIRST;
        WHILE v_idx IS NOT NULL LOOP
            IF NOT p_categorii.EXISTS(v_idx) THEN
                RAISE e_categorie_lipsa_pozitie;
            END IF;

            v_suma_totala := v_suma_totala + pret_final_loc(p_id_rulare, p_categorii(v_idx), p_reduceri_categ);

            v_idx := p_lista_locuri.NEXT(v_idx);
        END LOOP;

        RETURN v_suma_totala;
    END calc_total_locuri;

    -- afișare bilet 
    PROCEDURE afisare_bilet(p_id_bilet BILET.id_bilet%TYPE) IS
        v_email CLIENT.email%TYPE;
        v_data BILET.data_achizitie%TYPE;
        v_canal BILET.canal_achizitie%TYPE;
        v_plata BILET.tip_plata%TYPE;

        v_nr_total NUMBER;
        v_nr_validate NUMBER;
        v_nr_nevalidate NUMBER;
    BEGIN
        IF p_id_bilet IS NULL THEN
            RAISE_APPLICATION_ERROR(-20300, 'pkg_ticketing_cinema.afisare_bilet: id_bilet nu poate fi NULL!');
        END IF;

        BEGIN
            SELECT c.email, b.data_achizitie, b.canal_achizitie, b.tip_plata INTO v_email, v_data, v_canal, v_plata
            FROM BILET b
            JOIN CLIENT c ON c.id_client = b.id_client
            WHERE b.id_bilet = p_id_bilet;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_bilet_inexistent;
        END;

        SELECT 
            COUNT(*),
            SUM(CASE WHEN data_validare IS NOT NULL THEN 1 ELSE 0 END),
            SUM(CASE WHEN data_validare IS NULL THEN 1 ELSE 0 END)
        INTO v_nr_total, v_nr_validate, v_nr_nevalidate
        FROM BILET_LOC_RULARE
        WHERE id_bilet = p_id_bilet;

        DBMS_OUTPUT.PUT_LINE('------------------AFIȘATE BILET------------------');
        DBMS_OUTPUT.PUT_LINE('ID BILET: ' || p_id_bilet);
        DBMS_OUTPUT.PUT_LINE('Email client: ' || v_email);
        DBMS_OUTPUT.PUT_LINE('Data achiziție: ' || TO_CHAR(v_data, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('Canal achiziție: ' || v_canal);
        DBMS_OUTPUT.PUT_LINE('Tip plata: ' || v_plata);
        DBMS_OUTPUT.PUT_LINE('Locuri: ' || v_nr_total || ' (validate = ' || NVL(v_nr_validate,0) 
                            ||', nevalidate = ' || NVL(v_nr_nevalidate,0) || ')');
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------');
        DBMS_OUTPUT.NEW_LINE;

        FOR r IN (
            SELECT blr.id_rulare,
                blr.id_loc,
                l.id_sala, l.rand, l.coloana,
                blr.categorie_tarifare,
                blr.data_validare
            FROM BILET_LOC_RULARE blr
            JOIN LOC l ON l.id_loc = blr.id_loc
            WHERE blr.id_bilet = p_id_bilet
            ORDER BY blr.id_rulare, l.id_sala, l.rand, l.coloana
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('ID Rulare: ' || r.id_rulare);
            DBMS_OUTPUT.PUT_LINE('ID Loc: ' || r.id_loc);
            DBMS_OUTPUT.PUT_LINE('ID Sala: ' || r.id_sala || ' (rand = ' || r.rand || ', coloana = ' || r.coloana || ')');
            DBMS_OUTPUT.PUT_LINE('Categorie tarifare: ' || r.categorie_tarifare);
            DBMS_OUTPUT.PUT_LINE('Validare: ' || NVL(TO_CHAR(r.data_validare,'YYYY-MM-DD HH24:MI:SS'),'NEVALIDAT'));
            DBMS_OUTPUT.PUT_LINE('----------------------------------------------');
        END LOOP;

    EXCEPTION
        WHEN e_bilet_inexistent THEN 
            RAISE_APPLICATION_ERROR(-20301, 'pkg_ticketing_cinema.afisare_bilet: nu există biletul ' || p_id_bilet || '!');
    END afisare_bilet;

    PROCEDURE cumparare_bilet(p_email_client CLIENT.email%TYPE,
                        p_id_rulare RULARE_FILM.id_rulare%TYPE,
                        p_lista_locuri t_lista_locuri,
                        p_categorii t_categ,
                        p_reduceri_categ t_reduceri_categ,
                        p_canal_achizitie BILET.canal_achizitie%TYPE,
                        p_tip_plata BILET.tip_plata%TYPE,
                        rez_id_bilet OUT BILET.id_bilet%TYPE,
                        rez_total_platit OUT NUMBER) IS

        v_id_client CLIENT.id_client%TYPE;
        v_start_rulare RULARE_FILM.data_start%TYPE;
        v_id_sala_init LOC.id_sala%TYPE;
        v_id_sala_crt LOC.id_sala%TYPE;
        v_nr_atribuiri_existente NUMBER;
        v_id_sala_existenta LOC.id_sala%TYPE;
        v_idx PLS_INTEGER;

    BEGIN

        IF p_email_client IS NULL THEN
            RAISE_APPLICATION_ERROR(-20302, 'pkg_ticketing_cinema.cumparare_bilet: email client nu poate fi NULL!');
        END IF;
        IF p_id_rulare IS NULL THEN
            RAISE_APPLICATION_ERROR(-20303, 'pkg_ticketing_cinema.cumparare_bilet: id_rulare nu poate fi NULL!');
        END IF;

        IF p_lista_locuri IS NULL OR p_lista_locuri.COUNT = 0 THEN
            RAISE e_lista_goala_locuri;
        END IF;

        -- verificare dacă există categorie pentru fiecare loc
        v_idx := p_lista_locuri.FIRST;
        WHILE v_idx IS NOT NULL LOOP
            IF NOT p_categorii.EXISTS(v_idx) THEN
                RAISE e_categorie_lipsa_pozitie;
            END IF;

            v_idx := p_lista_locuri.NEXT(v_idx);
        END LOOP;

        -- obținere id_client pe baza email-ului
        BEGIN
            SELECT id_client INTO v_id_client
            FROM CLIENT
            WHERE email = p_email_client;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_client_inexistent;
        END;

        -- obținre dată de start a rulării
        BEGIN
            SELECT data_start INTO v_start_rulare
            FROM RULARE_FILM
            WHERE id_rulare = p_id_rulare;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_rulare_inexistenta;
        END;

        -- verificare dacă rularea a început deja
        IF SYSDATE > v_start_rulare THEN
            RAISE_APPLICATION_ERROR(-20304, 'pkg_ticketing_cinema.cumparare_bilet: nu se poate cumpăra după startul rulării!');
        END IF;

        -- verificare dacă roate locurile sunt din aceeași sală
        v_idx := p_lista_locuri.FIRST;
        v_id_sala_init := NULL;
        WHILE v_idx IS NOT NULL LOOP
            BEGIN
                SELECT id_sala INTO v_id_sala_crt
                FROM LOC
                WHERE id_loc = p_lista_locuri(v_idx);

            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    RAISE e_loc_inexistent;
            END;

            IF v_id_sala_init IS NULL THEN
                v_id_sala_init := v_id_sala_crt;
            ELSIF v_id_sala_init != v_id_sala_crt THEN
                RAISE e_locuri_din_sali_diferite;
            END IF;

            v_idx := p_lista_locuri.NEXT(v_idx);
        END LOOP;

        -- dacă rularea are deja locuri vândute => va trebui ca locurile să fie
        -- din acea sală

        SELECT COUNT(*) INTO v_nr_atribuiri_existente
        FROM BILET_LOC_RULARE
        WHERE id_rulare = p_id_rulare;

        IF v_nr_atribuiri_existente > 0 THEN
            SELECT DISTINCT l.id_sala INTO v_id_sala_existenta
            FROM BILET_LOC_RULARE blr
            JOIN LOC l ON l.id_loc = blr.id_loc
            WHERE blr.id_rulare = p_id_rulare
            FETCH FIRST 1 ROWS ONLY;

            IF v_id_sala_init != v_id_sala_existenta THEN
                RAISE e_rulare_are_alta_sala;
            END IF;
        END IF;

        rez_total_platit := calc_total_locuri(p_id_rulare, p_lista_locuri, p_categorii, p_reduceri_categ);

        SAVEPOINT inainte_de_inserare_bilet;

        INSERT INTO BILET(id_client, data_achizitie, canal_achizitie, tip_plata)
        VALUES (v_id_client, SYSDATE, UPPER(p_canal_achizitie), UPPER(p_tip_plata))
        RETURNING id_bilet INTO rez_id_bilet;

        BEGIN
            v_idx := p_lista_locuri.FIRST;
            WHILE v_idx IS NOT NULL LOOP
                INSERT INTO BILET_LOC_RULARE(id_bilet, id_loc, id_rulare, data_validare, categorie_tarifare)
                VALUES (rez_id_bilet, p_lista_locuri(v_idx), p_id_rulare, NULL, UPPER(p_categorii(v_idx)));

                v_idx := p_lista_locuri.NEXT(v_idx);
            END LOOP;

        EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN -- UNIQUE(id_rulare,id_loc) (dacă locul e deja ocupat)
                ROLLBACK TO inainte_de_inserare_bilet;
                RAISE e_loc_ocupat;
            WHEN OTHERS THEN
                ROLLBACK TO inainte_de_inserare_bilet;
                RAISE;
        END;
    EXCEPTION
        WHEN e_lista_goala_locuri THEN
            RAISE_APPLICATION_ERROR(-20305, 'pkg_ticketing_cinema.cumparare_bilet: lista de locuri este goală!');

        WHEN e_categorie_lipsa_pozitie THEN
            RAISE_APPLICATION_ERROR(-20306, 'pkg_ticketing_cinema.cumparare_bilet: lipsește categoria pentru un loc!');

        WHEN e_client_inexistent THEN
            RAISE_APPLICATION_ERROR(-20307, 'pkg_ticketing_cinema.cumparare_bilet: nu există client cu email-ul ' || p_email_client || '!');

        WHEN e_rulare_inexistenta THEN
            RAISE_APPLICATION_ERROR(-20308, 'pkg_ticketing_cinema.cumparare_bilet: nu există rulare cu id-ul ' || p_id_rulare || '!');

        WHEN e_loc_inexistent THEN
            RAISE_APPLICATION_ERROR(-20309, 'pkg_ticketing_cinema.cumparare_bilet: există un id_loc inexistent în listă!');

        WHEN e_locuri_din_sali_diferite THEN
            RAISE_APPLICATION_ERROR(-20310, 'pkg_ticketing_cinema.cumparare_bilet: locurile nu sunt din aceeași sală!');

        WHEN e_rulare_are_alta_sala THEN
            RAISE_APPLICATION_ERROR(-20311, 'pkg_ticketing_cinema.cumparare_bilet: rularea are deja locuri din altă sală!');

        WHEN e_loc_ocupat THEN
            RAISE_APPLICATION_ERROR(-20312, 'pkg_ticketing_cinema.cumparare_bilet: unul dintre locuri este deja ocupat pentru această rulare!');

        WHEN e_reducere_inexistenta THEN
            RAISE_APPLICATION_ERROR(-20313, 'pkg_ticketing_cinema.cumparare_bilet: lipsește reducerea pentru o categorie din listă!');

        WHEN e_reducere_invalida THEN
            RAISE_APPLICATION_ERROR(-20314, 'pkg_ticketing_cinema.cumparare_bilet: reducere invalidă (trebuie între 0 și 100)!');

        WHEN e_categorie_invalida THEN
            RAISE_APPLICATION_ERROR(-20315, 'pkg_ticketing_cinema.cumparare_bilet: categorie invalidă (nulă sau diferită de COPIL/ELEV/STUDENT/INTREG/SENIOR)');

    END cumparare_bilet;

    -- anulare bilet (ștergerea înregistrărilor din BILET și BILET_LOC_RULARE asociate, dacă nu există locuri validate)
    PROCEDURE anulare_bilet(p_id_bilet BILET.id_bilet%TYPE) IS
        v_nr_validateidari NUMBER;
        v_err NUMBER;
    BEGIN

        IF p_id_bilet IS NULL THEN
            RAISE_APPLICATION_ERROR(-20316, 'pkg_ticketing_cinema.anulare_bilet: id_bilet nu poate fi NULL!');
        END IF;

        BEGIN
            SELECT 1 INTO v_err 
            FROM BILET WHERE id_bilet = p_id_bilet;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_bilet_inexistent;
        END;

        SELECT COUNT(*) INTO v_nr_validateidari
        FROM BILET_LOC_RULARE
        WHERE id_bilet = p_id_bilet
        AND data_validare IS NOT NULL;

        IF v_nr_validateidari > 0 THEN
            RAISE e_bilet_deja_validat;
        END IF;

        -- daca ajunge aici => biletul nu a fost validat
        DELETE FROM BILET WHERE id_bilet = p_id_bilet; -- CASCADE pt BILET_LOC_RULARE

        DBMS_OUTPUT.PUT_LINE('Biletul cu id-ul ' || p_id_bilet || ' a fost anulat cu succes!');
    EXCEPTION
        WHEN e_bilet_inexistent THEN
            RAISE_APPLICATION_ERROR(-20317, 'pkg_ticketing_cinema.anulare_bilet: nu există biletul cu id-ul ' || p_id_bilet || '!');

        WHEN e_bilet_deja_validat THEN
            RAISE_APPLICATION_ERROR(-20318, 'pkg_ticketing_cinema.anulare_bilet: biletul are locuri validate, nu poate fi anulat!');
    END anulare_bilet;

    -- validarea tuturor locurilor nevalidate de pe un bilet
    PROCEDURE validare_bilet(p_id_bilet BILET.id_bilet%TYPE) IS
        v_nr_locuri_nevalidate NUMBER;
        v_err NUMBER;
    BEGIN
        IF p_id_bilet IS NULL THEN
            RAISE_APPLICATION_ERROR(-20319, 'pkg_ticketing_cinema.validare_bilet: id_bilet nu poate fi NULL!');
        END IF;

        BEGIN
            SELECT 1 INTO v_err
            FROM BILET
            WHERE id_bilet = p_id_bilet;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_bilet_inexistent;
        END;

        SELECT COUNT(*) INTO v_nr_locuri_nevalidate
        FROM BILET_LOC_RULARE
        WHERE id_bilet = p_id_bilet
        AND data_validare IS NULL;

        IF v_nr_locuri_nevalidate = 0 THEN
            RAISE_APPLICATION_ERROR(-20320,'pkg_ticketing_cinema.validare_bilet: nu există locuri nevalidate pe acest bilet!');
        END IF;

        UPDATE BILET_LOC_RULARE
        SET data_validare = SYSDATE
        WHERE id_bilet = p_id_bilet
        AND data_validare IS NULL;

        DBMS_OUTPUT.PUT_LINE('Biletul cu id-ul ' || p_id_bilet || ' a fost validat cu succes! (Toate locurile asociate biletului au fost validate)');
    EXCEPTION
        WHEN e_bilet_inexistent THEN
            RAISE_APPLICATION_ERROR(-20321, 'pkg_ticketing_cinema.validare_bilet: nu există biletul ' || p_id_bilet);
    END validare_bilet;

END pkg_ticketing_cinema;
/

-- rulare flux 

-- cumpărare bilet
DECLARE
  v_lista_locuri pkg_ticketing_cinema.t_lista_locuri := pkg_ticketing_cinema.t_lista_locuri(25, 26, 27);
  v_categ pkg_ticketing_cinema.t_categ;
  v_reduceri_categ pkg_ticketing_cinema.t_reduceri_categ;

  v_id_bilet NUMBER;
  v_total NUMBER;
BEGIN
    v_reduceri_categ('COPIL') := 80;
    v_reduceri_categ('ELEV') := 50;
    v_reduceri_categ('STUDENT') := 35;
    v_reduceri_categ('SENIOR') := 40;
    v_reduceri_categ('INTREG') := 0;

    v_categ(1) := 'STUDENT';
    v_categ(2) := 'STUDENT';
    v_categ(3) := 'INTREG';

    pkg_ticketing_cinema.cumparare_bilet('sorinamolnar@gmail.com', 1, v_lista_locuri, v_categ,
                                        v_reduceri_categ, 'SITE','CARD', v_id_bilet,v_total);

    DBMS_OUTPUT.PUT_LINE('Id bilet creat: ' || v_id_bilet);
    DBMS_OUTPUT.PUT_LINE('Total plătit: ' || v_total);
    DBMS_OUTPUT.NEW_LINE;
    pkg_ticketing_cinema.afisare_bilet(v_id_bilet);

END;
/

-- validare bilet

SELECT * FROM BILET;

SELECT * FROM BILET_LOC_RULARE WHERE id_bilet = 15;

BEGIN
    pkg_ticketing_cinema.validare_bilet(15);
    DBMS_OUTPUT.NEW_LINE;
    pkg_ticketing_cinema.afisare_bilet(15);

END;
/

-- încercare anulare (nu va reuși datorită validării)
BEGIN
    pkg_ticketing_cinema.anulare_bilet(15);
END;
/


SELECT * FROM BILET_LOC_RULARE WHERE id_bilet = 15;


-- cumpărare bilet
DECLARE
  v_lista_locuri pkg_ticketing_cinema.t_lista_locuri := pkg_ticketing_cinema.t_lista_locuri(125, 126, 127);
  v_categ pkg_ticketing_cinema.t_categ;
  v_reduceri_categ pkg_ticketing_cinema.t_reduceri_categ;

  v_id_bilet NUMBER;
  v_total NUMBER;
BEGIN
    v_reduceri_categ('COPIL') := 80;
    v_reduceri_categ('ELEV') := 20;
    v_reduceri_categ('STUDENT') := 15;
    v_reduceri_categ('SENIOR') := 20;
    v_reduceri_categ('INTREG') := 0;

    v_categ(1) := 'STUDENT';
    v_categ(2) := 'SENIOR';
    v_categ(3) := 'INTREG';

    pkg_ticketing_cinema.cumparare_bilet('afodor@gmail.com', 2, v_lista_locuri, v_categ,
                                        v_reduceri_categ, 'SITE','CARD', v_id_bilet,v_total);

    DBMS_OUTPUT.PUT_LINE('Id bilet creat: ' || v_id_bilet);
    DBMS_OUTPUT.PUT_LINE('Total plătit: ' || v_total);
    DBMS_OUTPUT.NEW_LINE;
    pkg_ticketing_cinema.afisare_bilet(v_id_bilet);
END;
/


-- anulare bilet

BEGIN
    pkg_ticketing_cinema.anulare_bilet(16);
END;
/


SELECT * FROM BILET_LOC_RULARE WHERE id_bilet = 16;

COMMIT;