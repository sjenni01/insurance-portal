-- Test 1: Reject broker commission rates above 100%
-- Expected result: CHECK constraint violation

insert into Brokers (BrokerFName, BrokerLName, LicenseNumber, Email, Phone, CommissionRate)
VALUES 
('Test', 'Broker', 'Test-BR-10001', 'test@example.com', '916-555-0199', 	110.00)

-- Test 1: Reject broker commission rates above 100%
-- Expected result: CHECK constraint violation

insert into Brokers (BrokerFName, BrokerLName, LicenseNumber, Email, Phone, CommissionRate)
VALUES 
('Test', 'Broker', 'Test-BR-10001', 'test@example.com', '916-555-0199', 	110.00)

SELECT *
FROM Brokers
WHERE LicenseNumber = 'Test-BR-10001';

-- Test 2: Reject negative basepremium 
-- Expected result: CHECK constraint violation

insert into Coverages (CoverageName, CovDescription, BasePremium)
VALUES 
('Test Coverage', 'Negative premium constraint test', -500.00)

-- Test 2: Reject negative coverage premiums

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Coverages (
        CoverageName,
        CovDescription,
        BasePremium
    )
    VALUES (
        'Test Coverage',
        'Negative premium constraint test',
        -500.00
    );

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Invalid premium was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        AND ERROR_MESSAGE() LIKE '%CK_Coverages_Base%'
        PRINT 'PASS: CHECK constraint rejected negative premium';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

--Test 3: Duplicate Broker License Number

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Brokers (
        BrokerFName,
        BrokerLName,
        LicenseNumber,
        Email,
        Phone,
        CommissionRate
    )
    VALUES (
        'John',
        'Smith',
        'BR-10001',
        'john@example.com',
        '916-555-0198',
        10.00
    );

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Duplicate License Number was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() IN (2627, 2601)
        AND ERROR_MESSAGE() LIKE '%UQ_Brokers_LicenseNumber%'
        PRINT 'PASS: UNIQUE constraint rejected duplicate license number';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;



-- Test 4: Reject NULL business names

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Insured
    SET BusinessName = NULL
    WHERE InsuredId = 1;

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: NULL Business Name was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 515
        AND ERROR_MESSAGE() LIKE '%BusinessName%'
        PRINT 'PASS: NULL Business Name rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

--Test 5: Foreign Key Constraint

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Quotes
    SET InsuredId = 999999
    WHERE QuoteId = 1;

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: FK InsuredId was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        AND ERROR_MESSAGE() LIKE '%FK_Quotes_InsuredId%'
        PRINT 'PASS: Foreign key rejected invalid InsuredId';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;


-- Test 6: Reject invalid quote statuses
-- Expected result: CHECK constraint violation

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Quotes
    SET Status = 'Pending'
    WHERE QuoteId = 2;

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Invalid quote status was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        AND ERROR_MESSAGE() LIKE '%CK_Quotes_Status%'
        PRINT 'PASS: Invalid quote status rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

-- Test 7: Reject expiration dates before effective dates
-- Expected result: CHECK constraint violation

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Quotes
    SET ExpDate = DATEADD(DAY, -1, EffDate)
    WHERE QuoteId = 1;

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Invalid expiration date was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        AND ERROR_MESSAGE() LIKE '%ExpDate%'
        PRINT 'PASS: Invalid expiration date rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

-- Test 8: Reject duplicate coverages on the same quote
-- Expected result: Composite UNIQUE constraint violation

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO QuoteCoverages (
        QuoteId,
        CoverageId,
        CoverageLimit,
        Premium
    )
    VALUES (
        1,
        1,
        1000000,
        1500.00
    );

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Duplicate quote coverage was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() IN (2627, 2601)
        AND ERROR_MESSAGE() LIKE '%QuoteCoverages%'
        PRINT 'PASS: Duplicate quote coverage rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

-- Test 9: Reject multiple policies associated with one quote
-- Expected result: UNIQUE constraint violation

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Policies (
        QuoteId,
        PolicyNumber,
        EffDate,
        ExpDate,
        Premium,
        CommissionRate,
        Status
    )
    VALUES (
        1,
        'TEST-POL-001',
        '2026-12-01',
        '2027-12-01',
        7000.00,
        12.50,
        'Active'
    );

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Multiple policies for one quote were accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() IN (2627, 2601)
        AND ERROR_MESSAGE() LIKE '%QuoteId%'
        PRINT 'PASS: Multiple policies for one quote rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

-- Test 10: Verify default quote status is Draft
-- Expected result: New quote automatically receives Draft status

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Quotes (
        InsuredId,
        BrokerId,
        EffDate,
        ExpDate,
        QuoteDate,
        QuoteExpDate
    )
    VALUES (
        1,
        1,
        '2027-01-01',
        '2028-01-01',
        '2026-12-01',
        '2026-12-31'
    );

    DECLARE @TestQuoteId INT = SCOPE_IDENTITY();

    IF EXISTS (
        SELECT 1
        FROM Quotes
        WHERE QuoteId = @TestQuoteId
            AND Status = 'Draft'
    )
        PRINT 'PASS: Default quote status is Draft';
    ELSE
        PRINT 'FAIL: Default quote status is incorrect';

    ROLLBACK TRANSACTION;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

-- Test 11: Prevent deletion of coverages referenced by quotes
-- Expected result: FOREIGN KEY constraint violation

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM Coverages
    WHERE CoverageId = 1;

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Referenced coverage was deleted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        AND ERROR_MESSAGE() LIKE '%QuoteCoverages%'
        PRINT 'PASS: Deletion of referenced coverage rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;

-- Test 12: Reject credit scores outside the permitted range
-- Expected result: CHECK constraint violation

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Owners
    SET CreditScore = 900
    WHERE OwnerId = 1;

    ROLLBACK TRANSACTION;

    PRINT 'FAIL: Invalid credit score was accepted';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        AND ERROR_MESSAGE() LIKE '%CreditScore%'
        PRINT 'PASS: Invalid credit score rejected';
    ELSE
        PRINT 'FAIL: Unexpected error - ' + ERROR_MESSAGE();
END CATCH;