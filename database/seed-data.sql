insert into Customers (BusinessName, ContactFName, ContactLName, Email, Phone, ContactAddress, City, ContactState, ZipCode)
VALUES 
('Sierra Construction', 'James', 'Wilson', 'james@example.com', '916-555-0101', 	'100 Main St', 'Sacramento', 'CA', '95814'),
('Pacific Logistics', 'Michael', 'Davis', Null, '916-555-0102', 	'200 Oak St', 'Roseville', 'CA', '95678'),
('Capital Roofing', 'Sarah', 'Miller', 'sarah@example.com', NULL, 	'300 Pine St', 'Folsom', 'CA', '95630');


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

insert into Quotes (CustomerId, BrokerId, QuoteDate, ExpiryDate, Status)
VALUES 
(1, 1, '2026-11-01', '2026-12-01', 'Bound'),
(1,2,'2026-11-15', '2026-12-15', 'Draft'),
(2,2,'2026-11-10', '2026-12-10', 'Approved'),
(2,3,'2026-11-20', '2026-12-20', 'Submitted'),
(3,1,'2026-11-05', '2026-12-05', 'Declined');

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

insert into Policies (QuoteId, PolicyNumber, StartDate, EndDate, Premium, Status)
VALUES 
(1, 'POL-2026-00001', '2026-12-01', '2027-12-01', 7000.00);