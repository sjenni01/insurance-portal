/*
    Project: Insurance Quoting Portal
    File: schema.sql
    Database: SQL Server

    Purpose:
    Creates the initial relational database schema
    for managing customers, brokers, insurance
    coverages, quotes and policies.
*/

-- Stores commercial insurance customer information
Create Table Customers (
CustomerId int Identity(1,1) Primary Key ,
BusinessName nvarchar(150) not null,
ContactFName nvarchar(50) not null,
ContactLName nvarchar(50) not null,
Email nvarchar(250) NULL,
Phone varchar(20) NULL,
ContactAddress nvarchar(250) not null,
City nvarchar(100) not null,
ContactState char(2) not null,
ZipCode varchar(10) not null,
CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
);

GO
-- Stores commercial insurance broker information
Create Table Brokers(
    BrokerId int Identity(1,1) Primary Key,
    BrokerFName nvarchar(50) not null,
    BrokerLName nvarchar(50) not null,
    LicenseNumber varchar(50) not null 
    CONSTRAINT UQ_Brokers_LicenseNumber UNIQUE,
    Email nvarchar(250) not NULL,
    Phone varchar(20) NULL,
    CommissionRate decimal(5,2) not null 
    CONSTRAINT CK_Brokers_CommissionRate
    check(CommissionRate Between 0 and 100),
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
);

GO
-- Stores commercial insurance coverage information
Create Table Coverages(
    CoverageId int Identity(1,1) Primary Key,
    CoverageName nvarchar(100) not null
    CONSTRAINT UQ_Coverages_CoverageName UNIQUE,
    CovDescription nvarchar(500) null,
    BasePrice decimal(18,2) not null 
    CONSTRAINT CK_Coverages_BasePrice 
    CHECK (BasePrice >= 0),
    IsActive bit not null
    CONSTRAINT DF_Coverages_IsActive DEFAULT 1,
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
);

GO
-- Stores customer quote information
Create Table Quotes(
    QuoteId int Identity(1,1) Primary Key,

    CustomerId int not null 
    CONSTRAINT FK_Quotes_CustomerId 
    FOREIGN KEY REFERENCES Customers(CustomerId),

    BrokerId int not null 
    CONSTRAINT FK_Quotes_BrokerId 
    FOREIGN KEY REFERENCES Brokers(BrokerId),

    QuoteDate DATE not null,
    ExpiryDate DATE not null,
  
    Status VARCHAR(20) NOT NULL
    CONSTRAINT DF_Quotes_Status DEFAULT 'Draft'
    CONSTRAINT CK_Quotes_Status Check(Status IN ('Draft','Submitted', 'Approved', 'Declined', 'Bound', 'Expired')),
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),

    CONSTRAINT CK_Quotes_ExpiryDate 
    check (ExpiryDate > QuoteDate)
);

GO
-- Junction table linking quotes to insurance coverages
Create Table QuoteCoverages(
    QuoteCoverageId int Identity(1,1) Primary Key,

    QuoteId int not null 
    CONSTRAINT FK_QuoteCoverages_QuoteId 
    FOREIGN KEY REFERENCES Quotes(QuoteId),

    CoverageId int not null 
    CONSTRAINT FK_QuoteCoverages_CoverageId 
    FOREIGN KEY REFERENCES Coverages(CoverageId),

    CoverageLimit Decimal(18,2) not null
    CONSTRAINT CK_QuoteCoverages_CoverageLimit
    CHECK (CoverageLimit > 0),
    
    Premium Decimal(18,2) not null
    CONSTRAINT CK_QuoteCoverages_Premium
    CHECK (Premium >= 0),
  
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),

    CONSTRAINT UQ_QuoteCoverages_QuoteId_CoverageId 
    UNIQUE (QuoteId, CoverageId)
);

GO
-- Stores customer policy information
Create Table Policies(
    PolicyId int Identity(1,1) Primary Key,

    QuoteId int not null 
    CONSTRAINT FK_Policies_QuoteId 
    FOREIGN KEY REFERENCES Quotes(QuoteId)
    CONSTRAINT UQ_Policies_QuoteId UNIQUE,

    PolicyNumber varchar(50) NOT NULL
    CONSTRAINT UQ_Policies_PolicyNumber UNIQUE,

    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    
    Premium Decimal(18,2) not null
    CONSTRAINT CK_Policies_Premium
    CHECK (Premium >= 0),
  
    Status VARCHAR(20) NOT NULL
    CONSTRAINT DF_Policies_Status DEFAULT 'Active'
    CONSTRAINT CK_Policies_Status Check(Status IN ('Active','Cancelled', 'Expired')),

    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),

   CONSTRAINT CK_Policies_EndDate_StartDate 
    check (EndDate > StartDate)
);