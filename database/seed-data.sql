INSERT INTO Suffix (SuffixName)
VALUES
    ('Jr.'),
    ('Sr.'),
    ('II'),
    ('III'),
    ('IV');

INSERT INTO BusinessType (BusinessTypeName)
VALUES
    ('Sole Proprietorship'),
    ('Limited Liability Company'),
    ('Corporation'),
    ('Partnership');

INSERT INTO CreditReference (CreditReferenceCode, CreditReferenceMessage)
VALUES
(100, 'Credit check successful'),
(200, 'No credit history found'),
(300, 'Credit report frozen'),
(400, 'Invalid applicant information'),
(500, 'Credit service unavailable');

insert into Insured (LicenseNumber, BusinessName, ContactFName, ContactMName, ContactLName, SuffixId, BusinessTypeId, Email, Phone, YearsExp, PhysicalAddress, PhysicalCity, PhysicalState, PhysicalZipCode, MailingAddress, MailingCity, MailingState, MailingZipCode, DBA, OwnerId, MailingSameAsPhysical)
VALUES 
('LIC-10001', 'Sierra Construction', 'James', 'Robert', 'Wilson', 1, 2, 'james@example.com', '916-555-0101', 15, '100 Main St', 'Sacramento', 'CA', '95814', '100 Main St', 'Sacramento', 'CA', '95814', 'Sierra Builders', 1, 1),
(NULL, 'Pacific Logistics', 'Michael', NULL, 'Davis', Null, 3, NULL, '916-555-0102', 8,	'200 Oak St', 'Roseville', 'CA', '95678',	'200 Oak St', 'Roseville', 'CA', '95678', NULL, 2, 1),
('LIC-10003', 'Capital Roofing', 'Sarah', NULL, 'Miller', NULL, 1, 'sarah@example.com', '916-555-0103', 5, 	'300 Pine St', 'Folsom', 'CA', '95630', '400 Cedar St', 'Folsom', 'CA', '95630', NULL, 3, 0);


insert into Brokers (BrokerFName, BrokerLName, LicenseNumber, Email, Phone, CommissionRate)
VALUES 
('David', 'Anderson', 'BR-10001', 'david@example.com', '916-555-0111', 	12.5),
('Jennifer', 'Thompson', 'BR-10002', 'jennifer@example.com', null, 	15.00),
('Robert', 'Martinez', 'BR-10003', 'robert@example.com', '916-555-0113', 10.75);

insert into Coverages (CoverageName, CovDescription, BasePrice)
VALUES 
('General Liability', 'Third-party bodily injury and property damage', 1500.00),
('Commercial Property', 'Protection for commercial buildings and property', 2500.00),
('Cyber Liability', 'Protection against cyber incidents and data breaches', 1200.00),
('Professional Liability', 'Protection against professional errors and omissions', 1800.00),
('Excess Liability', 'Additional liability coverage above primary limits', 3000.00);

INSERT INTO Owners (FName, MName, LName, SuffixId, CreditReferenceId, CreditScore, CreditCheckDate)
VALUES 
('James', 'Robert', 'Wilson', 1, 1, 745, '2026-10-30'),
('Michael', NULL, 'Davis', NULL, 1, 680, '2026-11-08'),
('Sarah', NULL, 'Miller', NULL, 3, NULL, '2026-11-04');

INSERT INTO Quotes (
    InsuredId,
    BrokerId,
    EffDate,
    ExpDate,
    Status,
    QuoteDate,
    QuoteExpDate,
    CreditReferenceId,
    CreditScore,
    CreditCheckDate
)
VALUES
    (1, 1, '2026-12-01', '2027-12-01', 'Bound',
     '2026-11-01', '2026-12-01', 1, 745, '2026-10-30'),

    (1, 2, '2027-01-01', '2028-01-01', 'Draft',
     '2026-11-15', '2026-12-15', NULL, NULL, NULL),

    (2, 2, '2027-01-01', '2028-01-01', 'Approved',
     '2026-11-10', '2026-12-10', 1, 680, '2026-11-08'),

    (2, 3, '2027-01-01', '2028-01-01', 'Submitted',
     '2026-11-20', '2026-12-20', 1, 680, '2026-11-08'),

    (3, 1, '2027-01-01', '2028-01-01', 'Declined',
     '2026-11-05', '2026-12-05', 3, NULL, '2026-11-04');

INSERT INTO QuoteExposures (
    QuoteId,
    AnnualPayroll,
    AnnualGrossRevenue,
    AnnualSubcontractorCosts
)
VALUES
    (1, 250000.00, 1500000.00, 150000.00),
    (2, 300000.00, 1000000.00, 100000.00),
    (3, 450000.00, 2500000.00, 0.00),
    (4, 500000.00, 3000000.00, 25000.00),
    (5, 100000.00, 750000.00, 200000.00);

insert into QuoteCoverages (QuoteId, CoverageId, CoverageLimit, Premium)
VALUES 
(1, 1, 1000000, 1500.00),
(1,2,2000000, 2500.00),
(1,5,5000000, 3000.00),
(2,1,1000000, 1750.00),
(2,3,500000,1200.00),
(3, 2, 3000000, 3500.00),
(3,4,1000000, 1800.00),
(4,1,2000000, 2250.00),
(4,3,1000000, 1600.00),
(5,4,1000000, 1800.00);

INSERT INTO Policies (
    QuoteId,
    PolicyNumber,
    EffDate,
    ExpDate,
    Premium,
    CommissionRate,
    Status
)
VALUES
    (1, 'POL-2026-00001', '2026-12-01',
     '2027-12-01', 7000.00, 12.50, 'Active');