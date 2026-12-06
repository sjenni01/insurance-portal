/*
    Project: Insurance Quoting Portal
    File: schema.sql
    Database: SQL Server

    Purpose:
    Creates the initial relational database schema
    for managing insureds, brokers, insurance
    coverages, quotes and policies.
*/



use SeanYK_Casualty

--lookup table for suffix

Create Table Suffix (
    SuffixId int Identity (1,1) Primary Key,
    SuffixName nvarchar(10) not null
    CONSTRAINT uq_Suffix_SuffixName UNIQUE,
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
)
--lookup table for business type
GO
Create Table BusinessType (
    BusinessTypeId int Identity (1,1) Primary Key,
    BusinessTypeName nvarchar(100) not null 
    CONSTRAINT UQ_BusinessType_BusinessTypeName UNIQUE,
    IsActive BIT NOT NULL
    CONSTRAINT DF_BusinessType_IsActive DEFAULT 1,
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
)

--lookup table for Credit Reference
GO
CREATE TABLE CreditReference (
    CreditReferenceId int Identity (1,1) Primary Key,
    CreditReferenceCode int NOT NULL
    CONSTRAINT UQ_CreditReference_CreditReferenceCode UNIQUE,
    CreditReferenceMessage NVARCHAR(250) NOT NULL,
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
)

-- Stores commercial insurance customer information

Create Table Insured (
InsuredId int Identity(1,1) Primary Key ,
LicenseNumber varchar(50) NULL,
BusinessName nvarchar(250) not null,
ContactFName nvarchar(50) not null,
ContactMName nvarchar(50) null,
ContactLName nvarchar(50) not null,
SuffixId int NULL
CONSTRAINT FK_Insured_SuffixId
FOREIGN KEY REFERENCES Suffix(SuffixId),
BusinessTypeId INT NOT NULL
CONSTRAINT FK_Insured_BusinessTypeId
FOREIGN KEY REFERENCES BusinessType(BusinessTypeId),
Email nvarchar(250) NULL,
Phone varchar(20) NOT NULL,
YearsExp INT NOT NULL
CONSTRAINT CK_Insured_YearsExp 
CHECK (YearsExp >= 0),
PhysicalAddress nvarchar(250) not null,
PhysicalCity nvarchar(100) not null,
PhysicalState char(2) not null,
PhysicalZipCode varchar(10) not null,
MailingAddress nvarchar(250) not null,
MailingCity nvarchar(100) not null,
MailingState char(2) not null,
MailingZipCode varchar(10) not null,
DBA NVARCHAR(250) NULL,
OwnerId INT NOT NULL
CONSTRAINT FK_Insured_OwnerId
FOREIGN KEY REFERENCES Owners(OwnerId),
MailingSameAsPhysical BIT NOT NULL
CONSTRAINT DF_Insured_MailingSameAsPhysical DEFAULT 1,
CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),
UpdatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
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
    BasePremium decimal(18,2) not null 
    CONSTRAINT CK_Coverages_BasePremium 
    CHECK (BasePremium >= 0),
    IsActive bit not null
    CONSTRAINT DF_Coverages_IsActive DEFAULT 1,
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
);

--stores owner information
GO
CREATE TABLE Owners(
    OwnerId int Identity(1,1) Primary Key,
    FName NVARCHAR(50) NOT NULL,
    MName NVARCHAR(50) Null,
    LName NVARCHAR(50) NOT NULL,
    SuffixId INT NULL
    CONSTRAINT FK_Owners_SuffixId 
    FOREIGN KEY REFERENCES Suffix(SuffixId),
    CreditReferenceId INT NULL
    CONSTRAINT FK_Owners_CreditReferenceId
    FOREIGN KEY REFERENCES CreditReference(CreditReferenceId),
    CreditScore INT NULL
    CONSTRAINT CK_Owners_CreditScore
    CHECK (CreditScore BETWEEN 300 and 850),
    CreditCheckDate DATETIME2 NULL,
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME()
)

GO
-- Stores customer quote information
Create Table Quotes(
    QuoteId int Identity(1,1) Primary Key,

    InsuredId int not null 
    CONSTRAINT FK_Quotes_InsuredId 
    FOREIGN KEY REFERENCES Insured(InsuredId),

    BrokerId int not null 
    CONSTRAINT FK_Quotes_BrokerId 
    FOREIGN KEY REFERENCES Brokers(BrokerId),

    EffDate DATE not null,
    ExpDate DATE not null,
  
    Status VARCHAR(20) NOT NULL
    CONSTRAINT DF_Quotes_Status DEFAULT 'Draft'
    CONSTRAINT CK_Quotes_Status Check(Status IN ('Draft','Submitted', 'Approved', 'Declined', 'Bound', 'Expired')),

    QuoteDate DATE NOT NULL,
    QuoteExpDate DATE NOT NULL,

    CreditReferenceId INT NULL
    CONSTRAINT FK_Quotes_CreditReferenceId
    FOREIGN KEY REFERENCES CreditReference(CreditReferenceId),
    CreditScore INT NULL
    CONSTRAINT CK_Quotes_CreditScore
    CHECK (CreditScore BETWEEN 300 and 850),
    CreditCheckDate DATETIME2 NULL,

    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT CK_Quotes_ExpDate 
    check (ExpDate > EffDate),

    CONSTRAINT CK_Quotes_QuoteExpDate 
    check (QuoteExpDate > QuoteDate)
);

--junction table linking quotes and rating info
GO
CREATE TABLE QuoteExposures (
QuoteExposureId INT IDENTITY(1,1) PRIMARY KEY,
QuoteId INT NOT NULL
CONSTRAINT FK_QuoteExposures_QuoteId 
FOREIGN KEY REFERENCES Quotes(QuoteId)
CONSTRAINT UQ_QuoteExposures_QuoteId UNIQUE,
AnnualPayroll DECIMAL(18,2) NOT NULL
CONSTRAINT CK_QuoteExposures_AnnualPayroll
CHECK (AnnualPayroll >= 0),
AnnualGrossRevenue DECIMAL(18,2) NOT NULL
CONSTRAINT CK_QuoteExposures_AnnualGrossRevenue
CHECK (AnnualGrossRevenue >= 0),
AnnualSubcontractorCosts DECIMAL(18,2) NOT NULL
CONSTRAINT CK_QuoteExposures_SubcontractorCosts
CHECK (AnnualSubcontractorCosts >= 0),
    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
)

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
    
    Premium Decimal(18,2) null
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

    EffDate DATE NOT NULL,
    ExpDate DATE NOT NULL,
    
    Premium Decimal(18,2) not null
    CONSTRAINT CK_Policies_Premium
    CHECK (Premium >= 0),

    CommissionRate DECIMAL(5,2) NOT NULL
    CONSTRAINT CK_Policies_CommissionRate
    CHECK (CommissionRate BETWEEN 0 and 100),
  
    Status VARCHAR(20) NOT NULL
    CONSTRAINT DF_Policies_Status DEFAULT 'Active'
    CONSTRAINT CK_Policies_Status Check(Status IN ('Active','Cancelled', 'Expired')),

    CreatedAt DATETIME2 not null DEFAULT SYSUTCDATETIME(),

   CONSTRAINT CK_Policies_EndDate_StartDate 
    check (ExpDate > EffDate)
);