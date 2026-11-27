-- Created by Redgate Data Modeler (https://datamodeler.redgate-platform.com)
-- Last modification date: 2026-11-24 16:48:36.693

-- tables
-- Table: Bagaz
CREATE TABLE Bagaz (
    id_bagazu int IDENTITY(1,1) NOT NULL,
    id_pasazer int IDENTITY(1,1) NOT NULL,
    id_lot int IDENTITY(1,1) NOT NULL,
    numer_etykiety varchar(30)  NOT NULL,
    kolor nvarchar(30)  NULL,
    opis nvarchar(255)  NULL,
    CONSTRAINT UQ_Bagaz_numer_etykiety UNIQUE (numer_etykiety),
    CONSTRAINT Bagaz_pk PRIMARY KEY  (id_bagazu)
);

-- Table: HistoriaStatusu
CREATE TABLE HistoriaStatusu (
    id_historia int IDENTITY(1,1) NOT NULL,
    id_zgloszenie int IDENTITY(1,1) NOT NULL,
    status_poprzedni nvarchar(30)  NULL,
    status_nowy nvarchar(30)  NOT NULL,
    data_zmiany datetime2  NOT NULL,
    uwagi nvarchar(255)  NULL,
    CONSTRAINT HistoriaStatusu_pk PRIMARY KEY  (id_historia)
);

-- Table: Lot
CREATE TABLE Lot (
    id_lot int  NOT NULL,
    numer_lotu varchar(10)  NOT NULL,
    lotnisko_wylotu char(3)  NOT NULL,
    lotnisko_przylotu char(3)  NOT NULL,
    data_wylotu datetime2  NOT NULL,
    data_przylotu datetime2  NOT NULL,
    CONSTRAINT Lot_pk PRIMARY KEY  (id_lot)
);

-- Table: Pasazer
CREATE TABLE Pasazer (
    id_pasazer int  NOT NULL,
    imie nvarchar(50)  NOT NULL,
    nazwisko nvarchar(80)  NOT NULL,
    email varchar(150)  NOT NULL,
    telefon varchar(20)  NULL,
    CONSTRAINT Pasazer_pk PRIMARY KEY  (id_pasazer)
);

-- Table: Zgloszenie
CREATE TABLE Zgloszenie (
    id_zgloszenie int  NOT NULL,
    id_bagazu int  NOT NULL,
    data_zgloszenia datetime2  NOT NULL,
    status nvarchar(30)  NOT NULL,
    opis_problemu nvarchar(500)  NOT NULL,
    adres_dostawy nvarchar(255)  NULL,
    data_zamkniecia datetime2  NULL,
    CONSTRAINT Zgloszenie_pk PRIMARY KEY  (id_zgloszenie)
);

-- foreign keys
-- Reference: Bagaz_Lot (table: Bagaz)
ALTER TABLE Bagaz ADD CONSTRAINT Bagaz_Lot
    FOREIGN KEY (id_lot)
    REFERENCES Lot (id_lot);

-- Reference: Bagaz_Pasazer (table: Bagaz)
ALTER TABLE Bagaz ADD CONSTRAINT Bagaz_Pasazer
    FOREIGN KEY (id_pasazer)
    REFERENCES Pasazer (id_pasazer);

-- Reference: HistoriaStatusu_Zgloszenie (table: HistoriaStatusu)
ALTER TABLE HistoriaStatusu ADD CONSTRAINT HistoriaStatusu_Zgloszenie
    FOREIGN KEY (id_zgloszenie)
    REFERENCES Zgloszenie (id_zgloszenie);

-- Reference: Zgloszenie_Bagaz (table: Zgloszenie)
ALTER TABLE Zgloszenie ADD CONSTRAINT Zgloszenie_Bagaz
    FOREIGN KEY (id_bagazu)
    REFERENCES Bagaz (id_bagazu);

-- End of file.

