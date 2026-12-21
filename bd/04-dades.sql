-- =====================================================================
-- Connectant la Ribera · Dades inicials
-- PostgreSQL l'executa la primera vegada que es crea el volum de la BD
-- (després de 01, 02 i 03). Substitueix l'antic importador de consola:
-- les dades de dades/sprint-1 i dades/complements ja estan aquí.
-- Les dades noves s'afegeixen amb INSERT.
-- =====================================================================

BEGIN;

--
--

--
-- Data for Name: comarca; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.comarca (id, nom) OVERRIDING SYSTEM VALUE VALUES (1, 'la Ribera Alta');
INSERT INTO public.comarca (id, nom) OVERRIDING SYSTEM VALUE VALUES (2, 'la Ribera Baixa');

--
-- Data for Name: forma_juridica; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.forma_juridica (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (1, 'FJ01', 'Administració autonòmica');
INSERT INTO public.forma_juridica (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (2, 'FJ02', 'Ajuntament');
INSERT INTO public.forma_juridica (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (3, 'FJ03', 'Associació');
INSERT INTO public.forma_juridica (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (4, 'FJ04', 'Fundació');
INSERT INTO public.forma_juridica (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (5, 'FJ05', 'Mancomunitat');

--
-- Data for Name: municipi; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (1, 'Alberic', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (2, 'Alcàntera de Xúquer', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (3, 'l’Alcúdia', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (4, 'Alfarb', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (5, 'Algemesí', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (6, 'Alginet', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (7, 'Alzira', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (8, 'Antella', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (9, 'Beneixida', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (10, 'Benifaió', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (11, 'Benimodo', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (12, 'Benimuslem', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (13, 'Carcaixent', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (14, 'Càrcer', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (15, 'Carlet', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (16, 'Castelló', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (17, 'Catadau', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (18, 'Cotes', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (19, 'l’Énova', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (20, 'Gavarda', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (21, 'Guadassuar', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (22, 'Llombai', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (23, 'Manuel', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (24, 'Massalavés', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (25, 'Montserrat', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (26, 'Montroi', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (27, 'la Pobla Llarga', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (28, 'Rafelguaraf', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (29, 'Real', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (30, 'Sant Joanet', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (31, 'Sellent', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (32, 'Senyera', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (33, 'Sumacàrcer', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (34, 'Tous', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (35, 'Turís', 1);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (36, 'Albalat de la Ribera', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (37, 'Almussafes', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (38, 'Benicull de Xúquer', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (39, 'Corbera', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (40, 'Cullera', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (41, 'Favara', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (42, 'Fortaleny', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (43, 'Llaurí', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (44, 'Polinyà de Xúquer', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (45, 'Riola', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (46, 'Sollana', 2);
INSERT INTO public.municipi (id, nom, comarca_id) OVERRIDING SYSTEM VALUE VALUES (47, 'Sueca', 2);

--
-- Data for Name: entitat; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (1, 'Ajuntament de Sueca', 2, 'Públic', NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (2, 'Generalitat Valenciana', 1, 'Públic', NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (3, 'AFASU', NULL, NULL, 'C. La Cenia, 11-A', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (4, 'AFEM RB', NULL, NULL, 'C/ Hort d''Artal, 3', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (5, 'Creu Roja — assemblea local de Sueca', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (6, 'Càritas Interparroquial de Sueca', NULL, NULL, 'Plaça Sant Pere', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (7, 'AMISUCO', 3, NULL, 'C/València 48', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (8, 'A Passar-ho Bé', 3, NULL, 'c/València ,48', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (9, 'AFUCOM', 3, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (10, 'Associació Esportiva i Cultural de Recuperació i Integració Social (SportsA)', 3, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (11, 'CEAR-PV', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (12, 'Hermanitas de los Ancianos Desamparados', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (13, 'Fundació CV Santos Andrés, Santiago y Miguel (SASM)', 4, NULL, 'Camino Les Sendroses, s/n', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (14, 'Fundación Marcelino Champagnat', 4, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (15, 'CEDA (Centro Especializado en Deshabituación de Adicciones)', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (16, 'APEMAR', 3, NULL, NULL, 36, NULL);
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (17, 'ANEC', 3, NULL, 'C/Madrid 4', 40, '46400');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (18, 'APASU', 3, NULL, 'C/Argent Tomas Catalán Simó 1', 47, '46410');
INSERT INTO public.entitat (id, nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal) OVERRIDING SYSTEM VALUE VALUES (19, 'Mancomunitat de la Ribera Baixa', 5, 'Públic', 'Avda José Maiques s/n', 47, '46410');

--
-- Data for Name: tipus_centre; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (1, 'TC01', 'Centre de serveis socials');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (2, 'TC02', 'Centre social o comunitari');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (3, 'TC03', 'Centre de dia');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (4, 'TC04', 'Centre residencial');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (5, 'TC05', 'Centre ocupacional');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (6, 'TC06', 'Centre d’atenció especialitzada');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (7, 'TC07', 'Centre d’acollida temporal');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (8, 'TC08', 'Local o seu associativa');
INSERT INTO public.tipus_centre (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (9, 'TC09', 'Altres');

--
-- Data for Name: centre; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (5, 'CEAM de Cullera', 6, NULL, NULL, 'C/ la Bega, 14', 40, '46400', 39.161500, -0.253700, 'punt_publicat', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (6, 'CPEE Miquel Burguera', NULL, 2, NULL, 'C/ Juan Alberola Beltran', 47, '46410', NULL, NULL, NULL, NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (14, 'Llar d’emancipació Cullera I', NULL, NULL, 14, NULL, 40, NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (15, 'Llar d’emancipació Cullera II', NULL, NULL, 14, NULL, 40, NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (21, 'Centre Integral de Majors de Sueca (CIM)', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (1, 'Residència de persones majors Sant Josep', 4, NULL, NULL, 'Placeta Convent, 14', 47, '46410', 39.202557, -0.315770, 'portal', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (2, 'Centre Ocupacional Municipal de Sueca (COM)', 5, 1, NULL, 'Avda Matemàtic Marzal, s/n', 47, '46410', 39.205236, -0.302416, 'carrer', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (3, 'Centre de CEAR-PV a Sueca', NULL, NULL, NULL, 'C/ La Punta 112,', 47, '46410', 39.204885, -0.307822, 'portal_proxim', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (4, 'Asil d’ancians de Sueca', 4, NULL, NULL, 'Avda del Mar, 2', 47, '46410', 39.206846, -0.309042, 'portal', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (7, 'Centre de dia per a persones amb problemes de salut mental greu', 3, NULL, 13, 'Camino les Cendroses, s/n', 47, '46410', 39.206569, -0.305854, 'carrer', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (8, 'Residència Santos Andrés y Santiago', 4, NULL, 13, 'Camino les Cendroses, s/n', 47, '46410', 39.206569, -0.305854, 'carrer', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (9, 'CEEM Galatea', 4, NULL, 13, 'C/ Agent Tomàs Català Simó, 12', 47, '46410', 39.198213, -0.308442, 'portal_proxim', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (10, 'SASM I', NULL, NULL, 13, 'C/ Sequer del Comte, 2', 47, '46410', 39.207193, -0.305970, 'portal', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (11, 'SASM II', NULL, NULL, 13, 'C/ Sequer del Comte, 31', 47, '46410', 39.206706, -0.304750, 'portal_proxim', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (12, 'Atenea', NULL, NULL, 13, 'C/ Agent Tomàs Català Simó, 14', 47, '46410', 39.198254, -0.308579, 'portal_proxim', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (13, 'Residència de discapacitat i dependència de Sueca', 4, NULL, 13, 'C/ Matemàtic Marzal, s/n', 47, '46410', 39.205236, -0.302416, 'carrer', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (16, 'Centro de Acogimiento Residencial de niños, niñas y adolescentes de Atención General La Encarnación', 7, NULL, NULL, 'Plaça Sant Pere', 47, '46410', 39.201788, -0.310457, 'carrer', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (17, 'CEDA', NULL, NULL, 15, 'L’Estany, 8', 40, '46409', 39.129614, -0.234607, 'portal', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (18, 'SANAR', 3, NULL, NULL, 'c/ Escultor Alfred Toràn, 2', 47, '46410', 39.201644, -0.306093, 'carrer', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (19, 'Solimar — Sollana', 4, NULL, NULL, 'Camino Estacadora s/n', 46, NULL, 39.274361, -0.384833, 'manual', NULL);
INSERT INTO public.centre (id, nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id, codi_postal, latitud, longitud, precisio_punt, imatge) OVERRIDING SYSTEM VALUE VALUES (20, 'Vitalia — Favara', 4, NULL, NULL, 'Avda Joan Fuster 3', 41, '46614', 39.127340, -0.287743, 'portal', NULL);

--
-- Data for Name: collectiu; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (1, 'COL_MAJORS', 'Persones majors');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (2, 'COL_ALZHEIMER', 'Persones amb Alzheimer i famílies');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (3, 'COL_DI', 'Persones amb discapacitat intel·lectual');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (4, 'COL_SM', 'Persones amb problemes de salut mental');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (5, 'COL_SMG', 'Persones amb problemes de salut mental greu');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (6, 'COL_INFANCIA', 'Infància i adolescència');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (7, 'COL_EXCLUSIO', 'Persones en risc d’exclusió social');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (8, 'COL_REFUGI', 'Persones refugiades o sol·licitants d’asil');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (9, 'COL_DISCAP', 'Persones amb discapacitat o dependència');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (10, 'COL_ADDICCIONS', 'Persones amb addiccions');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (11, 'COL_DONES', 'Dones');
INSERT INTO public.collectiu (id, codi, nom) OVERRIDING SYSTEM VALUE VALUES (12, 'COL_VIOLENCIA', 'Dones en situació de violència de gènere');

--
-- Data for Name: servei; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (1, 'Atenció residencial a persones majors — Sant Josep', 'ATENCIÓ PERSONES MAJORS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (2, 'Atenció a persones amb Alzheimer — AFASU', 'atenció integral persones amb Alzheimer', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (3, 'Atenció ocupacional — COM', 'Atenció persones amb diversitat funcional intel.lectual', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (4, 'SASEM', 'Rehabilitació psicosocial i inclusió comunitària', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (5, 'Punt de Trobada Familiar', NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (6, 'Suport a persones amb problemes de salut mental i famílies — AFEM RB', 'SUPORT I RECURSOS A FAMILIES I MALALTS MENTALS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (7, 'Atenció a persones en risc d’exclusió — Càritas', 'atenció persones amb risc d''exclusió', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (8, 'Oci i cultura — A Passar-ho Bé', 'SUPORT, OCI I CULTURA PERSONES AMB DIVERSITAT FUNCIONAL I INTEL·LECTUAL', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (9, 'Acolliment — CEAR-PV', 'REFUGIATS I SOL·LICITANTS D''ASIL', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (10, 'Atenció residencial a persones majors — asil', 'ALLOTJAMENT INTEGRAL PERSONES MAJORS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (11, 'Atenció a persones majors — CEAM Cullera', 'CENTRE  PERSONES MAJORS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (12, 'Jugue amb tú', 'Respir i atenció per a infants amb dependència o discapacitat.', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (13, 'Ludoteca Municipal de Sueca', 'XIQUETS/ES EDUC INFANTIL I PRIMARIA', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (14, 'Educació especial — Miquel Burguera', 'ATENCIÓ A MENORS AMB DISCAPACITAT O TRANSTORN GREU', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (15, 'Atenció diürna de salut mental — SASM', 'MALALTIA MENTAL CRÒNICA', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (16, 'Atenció residencial de salut mental — Santos Andrés y Santiago', 'MALALTIA MENTAL CRÒNICA', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (17, 'Atenció residencial — Galatea', 'CETRE ESPECIFIC MALALTIA MENTAL CRONICA', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (18, 'Habitatges amb suport — SASM', NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (19, 'Atenció residencial de discapacitat i dependència — SASM', 'DISCAPACITAT INTEL·LECTUAL GREU I/O DIVERSITAT FUNCIONAL', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (20, 'Programa residencial d’emancipació — Cullera', 'XIQUETS EN EXCLUSIÓ SOCIAL', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (21, 'Acolliment residencial de menors — La Encarnación', 'ACOLLIMENT DE MENORS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (22, 'Tractament d’addiccions — CEDA', 'PREVENCIÓ DROGUES  O ADICCIONS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (23, 'Atenció a persones majors — APEMAR', 'ATENCIÓ A MAJORS LOCALS I VOLTANTS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (24, 'Atenció a les addiccions — SANAR', 'PERSONES AMB ADICCIONS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (25, 'Atenció residencial a persones majors — Solimar Sollana', 'RESIDÈNCIA PERSONES MAJORS', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (26, 'Atenció residencial — Vitalia Favara', 'ASSISTÈNCIA EN SALUT MENTAL', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (27, 'Atenció a les dones — Ajuntament de Sueca', 'ATENCIÓ A DONES EN SITUACIÓ VULNERABILITAT I TREBALL PER LA PROMOCIÓ DE LA IGUALDAT ENTRE H I D', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (28, 'Atenció a les dones — Mancomunitat de la Ribera Baixa', 'ATENCIÓ A SITUACIONS VIOLENCIA GÈNERE I PROMOCIÓ IGUALDAT H I D', NULL, NULL, NULL, NULL, NULL);
INSERT INTO public.servei (id, nom, descripcio, modalitat_codi, via_acces, cobertura, imatge, observacions) OVERRIDING SYSTEM VALUE VALUES (29, 'Acompanyament i orientació — Creu Roja Sueca', 'Acompanyament a persones majors, envelliment actiu i atenció/orientació a persones vulnerables.', NULL, NULL, NULL, NULL, NULL);

--
-- Data for Name: contacte; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (1, 3, NULL, NULL, 'telèfon', '691 618 161', 0);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (2, 3, NULL, NULL, 'telèfon', '960 918 698', 1);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (3, 3, NULL, NULL, 'correu', 'alzheimer.sueca@gmail.com', 2);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (4, 3, NULL, NULL, 'web', 'https://www.alzheimersueca.com/', 3);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (5, 13, NULL, NULL, 'telèfon', '961703030', 0);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (6, 13, NULL, NULL, 'correu', 'fundacionsasm@fundacionsasm.org', 1);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (7, 13, NULL, NULL, 'web', 'https://fundacionsasm.org/', 2);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (8, NULL, 5, NULL, 'telèfon', '961719435', 0);
INSERT INTO public.contacte (id, entitat_id, centre_id, servei_id, tipus, valor, ordre) OVERRIDING SYSTEM VALUE VALUES (9, NULL, 5, NULL, 'correu', 'ceam_cullera@gva.es', 1);

--
-- Data for Name: font_importacio; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.font_importacio (id, nom, versio, data_darrera_carrega) OVERRIDING SYSTEM VALUE VALUES (1, 'ribera-sprint1', 3, '2026-12-21 11:48:30.354928+00');

--
-- Data for Name: prestacio; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (1, 2, 3);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (2, 4, 1);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (3, 5, 2);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (4, 6, 4);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (5, 7, 6);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (6, 8, 8);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (7, 9, 11);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (8, 11, 2);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (9, 12, 13);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (10, 13, 1);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (11, 15, 13);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (12, 16, 13);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (13, 17, 13);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (14, 18, 13);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (15, 19, 13);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (16, 20, 14);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (17, 22, 15);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (18, 23, 16);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (19, 27, 1);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (20, 28, 19);
INSERT INTO public.prestacio (id, servei_id, entitat_id) OVERRIDING SYSTEM VALUE VALUES (21, 29, 5);

--
-- Data for Name: horari; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (1, 3, NULL, NULL, NULL, 'DIARIA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (2, 4, NULL, NULL, NULL, 'DIARIA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (3, 6, NULL, NULL, NULL, 'DIARIA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (4, 7, NULL, NULL, NULL, 'PUNTUAL PROGRAMADA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (5, 8, NULL, NULL, NULL, 'CAPS SETMANA, VACANCES', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (6, 16, NULL, NULL, NULL, 'DIARI M/V', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (7, 17, NULL, NULL, NULL, 'DIARI M/V', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (8, 18, NULL, NULL, NULL, 'DIARIA/PUNTUAL', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (9, 19, NULL, NULL, NULL, 'PUNTUAL PROGRAMADA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (10, NULL, 2, NULL, NULL, 'DIARIA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (11, NULL, 5, NULL, NULL, 'DIARI', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (12, NULL, 6, NULL, NULL, 'DIARI', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (13, NULL, 9, NULL, NULL, 'RESIDENCIAL O DIARIA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (14, NULL, 16, NULL, NULL, 'RESIDENCIAL O DIARIA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (15, NULL, NULL, 2, NULL, 'DIARI', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (16, NULL, NULL, 3, NULL, 'PUNTUAL PROGRAMADA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (17, NULL, NULL, 9, NULL, 'PUNTUAL PROGRAMADA', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (18, NULL, NULL, 10, NULL, 'VESPRADES/VACANCES', 'Europe/Madrid', NULL, NULL, 0);
INSERT INTO public.horari (id, entitat_id, centre_id, prestacio_id, tipus, descripcio, zona_horaria, vigent_des_de, vigent_fins_a, ordre) OVERRIDING SYSTEM VALUE VALUES (19, NULL, NULL, 19, NULL, 'PUNTUAL PROGRAMADA', 'Europe/Madrid', NULL, NULL, 0);

--
-- Data for Name: franja; Type: TABLE DATA; Schema: public; Owner: -
--

--
-- Data for Name: identitat_importacio; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'comarca', 'COM_RA', 1);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN01', 1);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN02', 2);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN03', 3);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN04', 4);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN05', 5);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN06', 6);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN07', 7);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN08', 8);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN09', 9);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN10', 10);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN11', 11);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN12', 12);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN13', 13);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN14', 14);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN15', 15);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN16', 16);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN17', 17);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN18', 18);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN19', 19);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN20', 20);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN21', 21);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN22', 22);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN23', 23);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN24', 24);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN25', 25);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN26', 26);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN27', 27);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN28', 28);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN29', 29);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN30', 30);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN31', 31);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN32', 32);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN33', 33);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN34', 34);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN35', 35);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'comarca', 'COM_RB', 2);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN36', 36);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN37', 37);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN38', 38);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN39', 39);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN40', 40);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN41', 41);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN42', 42);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN43', 43);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN44', 44);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN45', 45);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN46', 46);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'municipi', 'MUN47', 47);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT01', 1);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT02', 2);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT03', 3);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT04', 4);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT05', 5);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT06', 6);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT07', 7);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT08', 8);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT09', 9);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT10', 10);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT11', 11);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT12', 12);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT13', 13);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT14', 14);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT15', 15);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT16', 16);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT17', 17);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT18', 18);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'entitat', 'ENT19', 19);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN01', 1);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN02', 2);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN03', 3);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN04', 4);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN05', 5);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN06', 6);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN07', 7);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN08', 8);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN09', 9);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN10', 10);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN11', 11);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN12', 12);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN13', 13);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN14', 14);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN15', 15);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN16', 16);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN17', 17);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN18', 18);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN19', 19);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN20', 20);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'centre', 'CEN21', 21);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER01', 1);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER02', 2);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER03', 3);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER04', 4);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER05', 5);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER06', 6);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER07', 7);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER09', 8);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER10', 9);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER11', 10);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER12', 11);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER13', 12);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER14', 13);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER15', 14);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER16', 15);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER17', 16);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER18', 17);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER19', 18);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER20', 19);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER21', 20);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER22', 21);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER23', 22);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER24', 23);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER26', 24);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER28', 25);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER29', 26);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER30', 27);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER31', 28);
INSERT INTO public.identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id) VALUES (1, 'servei', 'SER32', 29);

--
-- Data for Name: prestacio_centre; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (8, 5);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (11, 7);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (12, 8);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (13, 9);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (14, 10);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (14, 11);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (14, 12);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (15, 13);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (16, 14);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (16, 15);
INSERT INTO public.prestacio_centre (prestacio_id, centre_id) VALUES (17, 17);

--
-- Data for Name: registre_desactivat; Type: TABLE DATA; Schema: public; Owner: -
--

--
-- Data for Name: servei_collectiu; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (1, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (2, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (2, 2);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (3, 3);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (4, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (5, 6);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (6, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (7, 7);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (8, 3);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (9, 8);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (10, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (11, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (12, 6);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (12, 9);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (13, 6);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (14, 9);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (15, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (15, 5);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (16, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (16, 5);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (17, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (18, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (19, 9);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (19, 3);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (20, 6);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (20, 7);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (21, 6);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (22, 10);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (23, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (24, 10);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (25, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (26, 4);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (27, 11);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (28, 11);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (28, 12);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (29, 1);
INSERT INTO public.servei_collectiu (servei_id, collectiu_id) VALUES (29, 7);

--
-- Data for Name: usuari; Type: TABLE DATA; Schema: public; Owner: -
--

--
-- Data for Name: vacant; Type: TABLE DATA; Schema: public; Owner: -
--

--
-- Seqüència: categoria_ocupacio_id_seq
--

SELECT pg_catalog.setval('public.categoria_ocupacio_id_seq', 11, true);

--
-- Seqüència: centre_id_seq
--

SELECT pg_catalog.setval('public.centre_id_seq', 21, true);

--
-- Seqüència: collectiu_id_seq
--

SELECT pg_catalog.setval('public.collectiu_id_seq', 12, true);

--
-- Seqüència: comarca_id_seq
--

SELECT pg_catalog.setval('public.comarca_id_seq', 2, true);

--
-- Seqüència: contacte_id_seq
--

SELECT pg_catalog.setval('public.contacte_id_seq', 9, true);

--
-- Seqüència: entitat_id_seq
--

SELECT pg_catalog.setval('public.entitat_id_seq', 19, true);

--
-- Seqüència: font_importacio_id_seq
--

SELECT pg_catalog.setval('public.font_importacio_id_seq', 1, true);

--
-- Seqüència: forma_juridica_id_seq
--

SELECT pg_catalog.setval('public.forma_juridica_id_seq', 5, true);

--
-- Seqüència: franja_id_seq
--

SELECT pg_catalog.setval('public.franja_id_seq', 1, false);

--
-- Seqüència: horari_id_seq
--

SELECT pg_catalog.setval('public.horari_id_seq', 19, true);

--
-- Seqüència: municipi_id_seq
--

SELECT pg_catalog.setval('public.municipi_id_seq', 47, true);

--
-- Seqüència: prestacio_id_seq
--

SELECT pg_catalog.setval('public.prestacio_id_seq', 21, true);

--
-- Seqüència: servei_id_seq
--

SELECT pg_catalog.setval('public.servei_id_seq', 29, true);

--
-- Seqüència: tipus_centre_id_seq
--

SELECT pg_catalog.setval('public.tipus_centre_id_seq', 9, true);

--
-- Seqüència: usuari_id_seq
--

SELECT pg_catalog.setval('public.usuari_id_seq', 1, false);

--
-- Seqüència: vacant_id_seq
--

SELECT pg_catalog.setval('public.vacant_id_seq', 1, false);

--
--


COMMIT;
