
USE [2019SBD];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N's35867.Pasazer', 'U') IS NOT NULL
       OR OBJECT_ID(N's35867.Lot', 'U') IS NOT NULL
       OR OBJECT_ID(N's35867.Bagaz', 'U') IS NOT NULL
       OR OBJECT_ID(N's35867.Zgloszenie', 'U') IS NOT NULL
       OR OBJECT_ID(N's35867.HistoriaStatusu', 'U') IS NOT NULL
    BEGIN
        THROW 51000,
          'Tabela projektu juz istnieje. Przerwano.',
          1;
    END;

    
    -- 1. TWORZENIE TABEL
   

    CREATE TABLE [s35867].Pasazer (
        id_pasazer INT IDENTITY(1,1) NOT NULL,
        imie NVARCHAR(50) NOT NULL,
        nazwisko NVARCHAR(80) NOT NULL,
        email VARCHAR(150) NOT NULL,
        telefon VARCHAR(20) NULL,

        CONSTRAINT PK_BagProject_Pasazer
            PRIMARY KEY (id_pasazer)
    );

    CREATE TABLE [s35867].Lot (
        id_lot INT IDENTITY(1,1) NOT NULL,
        numer_lotu VARCHAR(10) NOT NULL,
        lotnisko_wylotu CHAR(3) NOT NULL,
        lotnisko_przylotu CHAR(3) NOT NULL,
        data_wylotu DATETIME2 NOT NULL,
        data_przylotu DATETIME2 NOT NULL,

        CONSTRAINT PK_BagProject_Lot
            PRIMARY KEY (id_lot)
    );

    CREATE TABLE [s35867].Bagaz (
        id_bagazu INT IDENTITY(1,1) NOT NULL,
        id_pasazer INT NOT NULL,
        id_lot INT NOT NULL,
        numer_etykiety VARCHAR(30) NOT NULL,
        kolor NVARCHAR(30) NULL,
        opis NVARCHAR(255) NULL,

        CONSTRAINT PK_BagProject_Bagaz
            PRIMARY KEY (id_bagazu),

        CONSTRAINT UQ_BagProject_Etykieta
            UNIQUE (numer_etykiety),

        CONSTRAINT FK_BagProject_Bagaz_Pasazer
            FOREIGN KEY (id_pasazer)
            REFERENCES [s35867].Pasazer(id_pasazer),

        CONSTRAINT FK_BagProject_Bagaz_Lot
            FOREIGN KEY (id_lot)
            REFERENCES [s35867].Lot(id_lot)
    );

    CREATE TABLE [s35867].Zgloszenie (
        id_zgloszenie INT IDENTITY(1,1) NOT NULL,
        id_bagazu INT NOT NULL,
        data_zgloszenia DATETIME2 NOT NULL,
        status NVARCHAR(30) NOT NULL,
        opis_problemu NVARCHAR(500) NOT NULL,
        adres_dostawy NVARCHAR(255) NULL,
        data_zamkniecia DATETIME2 NULL,

        CONSTRAINT PK_BagProject_Zgloszenie
            PRIMARY KEY (id_zgloszenie),

        CONSTRAINT FK_BagProject_Zgloszenie_Bagaz
            FOREIGN KEY (id_bagazu)
            REFERENCES [s35867].Bagaz(id_bagazu),

        CONSTRAINT CK_BagProject_Status
            CHECK (status IN (
                N'Nowe',
                N'W weryfikacji',
                N'W poszukiwaniu',
                N'Odnaleziony',
                N'Nieodnaleziony',
                N'Dostarczony',
                N'Zamknięty'
            ))
    );

    CREATE TABLE [s35867].HistoriaStatusu (
        id_historia INT IDENTITY(1,1) NOT NULL,
        id_zgloszenie INT NOT NULL,
        status_poprzedni NVARCHAR(30) NULL,
        status_nowy NVARCHAR(30) NOT NULL,
        data_zmiany DATETIME2 NOT NULL,
        uwagi NVARCHAR(255) NULL,

        CONSTRAINT PK_BagProject_Historia
            PRIMARY KEY (id_historia),

        CONSTRAINT FK_BagProject_Historia_Zgloszenie
            FOREIGN KEY (id_zgloszenie)
            REFERENCES [s35867].Zgloszenie(id_zgloszenie)
    );

  
    -- 2. PRZYKLADOWE DANE
    

    -- Pasazerowie
    INSERT INTO [s35867].Pasazer
        (imie, nazwisko, email, telefon)
    VALUES
        (N'Anna', N'Kowalska',
         'anna@example.com', '500100200'),
        (N'Jan', N'Nowak',
         'jan@example.com', '500200300'),
        (N'Marta', N'Zielińska',
         'marta@example.com', '500300400'),
        (N'Piotr', N'Maj',
         'piotr@example.com', NULL);

    -- Loty
    INSERT INTO [s35867].Lot
        (numer_lotu, lotnisko_wylotu,
         lotnisko_przylotu, data_wylotu,
         data_przylotu)
    VALUES
        ('FL101', 'WAW', 'FRA',
         '2026-11-10T09:00:00',
         '2026-11-10T10:45:00'),

        ('FL202', 'WAW', 'CDG',
         '2026-11-22T12:00:00',
         '2026-11-22T14:30:00'),

        ('FL303', 'KRK', 'AMS',
         '2026-10-20T07:00:00',
         '2026-10-20T09:00:00'),

        ('FL404', 'WAW', 'VIE',
         '2026-11-23T08:00:00',
         '2026-11-23T09:20:00');

    -- Bagaze
    INSERT INTO [s35867].Bagaz
        (id_pasazer, id_lot, numer_etykiety,
         kolor, opis)
    VALUES
        (1, 1, '1000000001',
         N'Czerwony', N'Duża walizka na kółkach'),

        (2, 2, '1000000002',
         N'Czarny', N'Mała walizka kabinowa'),

        (3, 3, '1000000003',
         N'Niebieski', N'Walizka z naklejkami'),

        (4, 4, '1000000004',
         N'Szary', N'Walizka materiałowa');

    -- Zgloszenia
    INSERT INTO [s35867].Zgloszenie
        (id_bagazu, data_zgloszenia, status,
         opis_problemu, adres_dostawy,
         data_zamkniecia)
    VALUES
        (1, '2026-11-10T12:00:00', N'Zamknięty',
         N'Bagaż nie pojawił się po przylocie.',
         N'Warszawa, ul. Przykładowa 10',
         '2026-11-13T15:00:00'),

        (2, '2026-11-22T18:00:00',
         N'W poszukiwaniu',
         N'Brak bagażu na lotnisku docelowym.',
         N'Warszawa, ul. Testowa 5',
         NULL),

        (3, '2026-10-20T12:00:00',
         N'Nieodnaleziony',
         N'Bagaż nie dotarł po zakończeniu lotu.',
         N'Kraków, ul. Przykładowa 20',
         NULL),

        (4, '2026-11-23T10:00:00',
         N'W weryfikacji',
         N'Zgłoszenie opóźnionego bagażu.',
         NULL,
         NULL);

    -- 3. HISTORIA STATUSOW
   

    INSERT INTO [s35867].HistoriaStatusu
        (id_zgloszenie, status_poprzedni,
         status_nowy, data_zmiany, uwagi)
    VALUES
        (1, NULL, N'Nowe',
         '2026-11-10T12:00:00',
         N'Utworzono zgłoszenie'),

        (1, N'Nowe', N'W weryfikacji',
         '2026-11-10T13:00:00',
         N'Rozpoczęto weryfikację'),

        (1, N'W weryfikacji', N'W poszukiwaniu',
         '2026-11-10T16:00:00',
         N'Rozpoczęto poszukiwania'),

        (1, N'W poszukiwaniu', N'Odnaleziony',
         '2026-11-12T10:00:00',
         N'Odnaleziono bagaż'),

        (1, N'Odnaleziony', N'Dostarczony',
         '2026-11-13T14:00:00',
         N'Dostarczono pasażerowi'),

        (1, N'Dostarczony', N'Zamknięty',
         '2026-11-13T15:00:00',
         N'Zakończono sprawę'),

        (2, NULL, N'Nowe',
         '2026-11-22T18:00:00', NULL),

        (2, N'Nowe', N'W weryfikacji',
         '2026-11-22T19:00:00', NULL),

        (2, N'W weryfikacji', N'W poszukiwaniu',
         '2026-11-23T08:00:00',
         N'Trwają poszukiwania'),

        (3, NULL, N'Nowe',
         '2026-10-20T12:00:00', NULL),

        (3, N'Nowe', N'W weryfikacji',
         '2026-10-20T13:00:00', NULL),

        (3, N'W weryfikacji', N'W poszukiwaniu',
         '2026-10-21T10:00:00', NULL),

        (3, N'W poszukiwaniu', N'Nieodnaleziony',
         '2026-11-18T13:00:00',
         N'Sprawa do dalszej obsługi'),

        (4, NULL, N'Nowe',
         '2026-11-23T10:00:00', NULL),

        (4, N'Nowe', N'W weryfikacji',
         '2026-11-23T11:00:00',
         N'Trwa sprawdzanie danych');

    COMMIT TRANSACTION;

    PRINT N'Tabele i dane utworzono poprawnie.';

  
    -- 4. KONTROLA LICZBY REKORDOW
    

    SELECT N'Pasazer' AS Tabela, COUNT(*) AS Liczba
    FROM [s35867].Pasazer
    UNION ALL
    SELECT N'Lot', COUNT(*) FROM [s35867].Lot
    UNION ALL
    SELECT N'Bagaz', COUNT(*) FROM [s35867].Bagaz
    UNION ALL
    SELECT N'Zgloszenie', COUNT(*)
    FROM [s35867].Zgloszenie
    UNION ALL
    SELECT N'HistoriaStatusu', COUNT(*)
    FROM [s35867].HistoriaStatusu;

    
    -- 5. ZAPYTANIA SQL DO PORTFOLIO
    

    -- ZAPYTANIE 1: Aktywne zgloszenia

    SELECT
        z.id_zgloszenie,
        p.imie,
        p.nazwisko,
        l.numer_lotu,
        b.numer_etykiety,
        z.status
    FROM [s35867].Zgloszenie z
    JOIN [s35867].Bagaz b
        ON z.id_bagazu = b.id_bagazu
    JOIN [s35867].Pasazer p
        ON b.id_pasazer = p.id_pasazer
    JOIN [s35867].Lot l
        ON b.id_lot = l.id_lot
    WHERE z.status <> N'Zamknięty'
    ORDER BY z.id_zgloszenie;

    -- ZAPYTANIE 2: Zgloszenia pasazera nr 2

    SELECT
        p.imie,
        p.nazwisko,
        b.numer_etykiety,
        z.status,
        z.opis_problemu
    FROM [s35867].Pasazer p
    JOIN [s35867].Bagaz b
        ON p.id_pasazer = b.id_pasazer
    JOIN [s35867].Zgloszenie z
        ON b.id_bagazu = z.id_bagazu
    WHERE p.id_pasazer = 2;

    -- ZAPYTANIE 3: Historia zgloszenia nr 1

    SELECT
        status_poprzedni,
        status_nowy,
        data_zmiany,
        uwagi
    FROM [s35867].HistoriaStatusu
    WHERE id_zgloszenie = 1
    ORDER BY data_zmiany;

    -- ZAPYTANIE 4: Liczba zgloszen wg statusu

    SELECT
        status,
        COUNT(*) AS liczba_zgloszen
    FROM [s35867].Zgloszenie
    GROUP BY status
    ORDER BY liczba_zgloszen DESC;

    -- ZAPYTANIE 5: Problematyczne bagaze

    SELECT
        z.id_zgloszenie,
        p.imie,
        p.nazwisko,
        b.numer_etykiety,
        z.status
    FROM [s35867].Zgloszenie z
    JOIN [s35867].Bagaz b
        ON z.id_bagazu = b.id_bagazu
    JOIN [s35867].Pasazer p
        ON b.id_pasazer = p.id_pasazer
    WHERE z.status IN (
        N'W poszukiwaniu',
        N'Nieodnaleziony'
    );

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
