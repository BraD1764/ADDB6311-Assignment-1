-- QUESTION 2:
CREATE DATABASE EarlsKayakingStore;
GO

USE EarlsKayakingStore;
GO


DROP TABLE IF EXISTS KAYAK_UPGRADES;
DROP TABLE IF EXISTS CUSTOMER;
DROP TABLE IF EXISTS KAYAKS;
DROP TABLE IF EXISTS UPGRADES;
GO

-- Basic info about the kayaks in stock
CREATE TABLE KAYAKS (
    kayak_id INT PRIMARY KEY,
    kayak_type VARCHAR(50),
    kayak_model VARCHAR(20),
    manufacturer VARCHAR(30)
);

-- Customer details - who's buying from us
CREATE TABLE CUSTOMER (
    cust_id VARCHAR(10) PRIMARY KEY,
    cust_fname VARCHAR(30),
    cust_sname VARCHAR(30),
    cust_address VARCHAR(50),
    cust_contact VARCHAR(15)
);

-- The different upgrade options we offer
CREATE TABLE UPGRADES (
    upgrade_id INT PRIMARY KEY,
    upgrade_work VARCHAR(50),
    upgrade_date DATE,
    upgrade_hrs INT
);

-- This table links everything together - which customer got what upgrade on which kayak
CREATE TABLE KAYAK_UPGRADES (
    kayak_upgrade_num INT PRIMARY KEY,
    kayak_upgrade_date DATE,
    kayak_upgrade_amt DECIMAL(10,2),
    kayak_id INT FOREIGN KEY REFERENCES KAYAKS(kayak_id),
    cust_id VARCHAR(10) FOREIGN KEY REFERENCES CUSTOMER(cust_id),
    upgrade_id INT FOREIGN KEY REFERENCES UPGRADES(upgrade_id)
);
GO

-- Adding the kayaks we have available
INSERT INTO KAYAKS VALUES
(12345, 'Single Seater', 'K100', 'FeelFree'),
(54321, 'Tandem Seater', 'J55', 'Roamer'),
(78945, 'Fishing Kayak', 'H9000', 'Wavesport'),
(98754, 'Hobie Kayak', 'A450', 'Gemini'),
(55311, 'Canadian Style', 'L920', 'Surge');

-- Putting in our customer list
INSERT INTO CUSTOMER VALUES
('C115', 'Jeff', 'Willis', '3 Main Road', '0821253659'),
('C116', 'Andre', 'Watson', '13 Cape Road', '0769658547'),
('C117', 'Wallis', 'Smith', '3 Mountain Road', '0863256574'),
('C118', 'Alex', 'Hanson', '8 Circle Road', '0762356587'),
('C119', 'Bob', 'Bitterhout', '15 Main Road', '0821235258'),
('C120', 'Thando', 'Zolani', '88 Summer Road', '0847541254'),
('C121', 'Philip', 'Jackson', '3 Long Road', '0745556658'),
('C122', 'Sarah', 'Jones', '7 Sea Road', '0814745745');

-- The types of upgrades we can do
INSERT INTO UPGRADES VALUES
(1, 'Sonar Device', '2022-07-15', 5),
(2, 'Padded Seats', '2022-07-18', 3),
(3, 'GoPro Camera Mount', '2022-07-19', 10);

-- Records of actual upgrades that have been done
INSERT INTO KAYAK_UPGRADES VALUES
(101, '2019-07-27', 75, 98754, 'C121', 3),
(102, '2019-07-20', 30, 12345, 'C120', 2),
(103, '2019-07-23', 75, 55311, 'C119', 1),
(104, '2019-07-17', 50, 54321, 'C117', 1),
(105, '2019-07-19', 30, 12345, 'C122', 2);
GO


-- QUESTION 3:
-- Q.3.1 Creating the users with their passwords

-- Tshepo needs to be able to look at data but not change anything
CREATE LOGIN Tshepo WITH PASSWORD = 'tmphoabc2023';
CREATE USER Tshepo FOR LOGIN Tshepo;
GRANT SELECT TO Tshepo;

-- Mya handles data entry so she needs insert rights
CREATE LOGIN Mya WITH PASSWORD = 'mrobertabc2023';
CREATE USER Mya FOR LOGIN Mya;
GRANT INSERT TO Mya;
GO

/*
Q.3.2 Why splitting up duties matters:

The main reason we do this is we don't want one person 
having all the keys. If Tshepo only has SELECT access then he 
can run reports and check things but he can't accidentally delete the customer 
list or mess with sales figures. Mya on the other hand can punch in new upgrade 
jobs but she can't go snooping through all the customer data or change existing 
records. 

*/


-- QUESTION 4: 
SELECT 
    ku.kayak_id AS KAYAK_ID,
    ku.cust_id AS CUST_ID,
    u.upgrade_hrs AS UPGRADE_HRS,
    ku.kayak_upgrade_amt AS KAYAK_UPGRADE_AMT,
    (u.upgrade_hrs * ku.kayak_upgrade_amt) AS TOTAL
FROM 
    KAYAK_UPGRADES ku
JOIN 
    UPGRADES u ON ku.upgrade_id = u.upgrade_id
ORDER BY 
    ku.kayak_upgrade_num;
GO


-- QUESTION 5:
SELECT 
    c.cust_fname + ' ' + c.cust_sname AS CUSTOMER,
    k.kayak_type AS KAYAK_TYPE,
    u.upgrade_hrs AS UPGRADE_HRS,
    u.upgrade_work AS UPGRADE_WORK,
    ku.kayak_upgrade_amt AS KAYAK_UPGRADE_AMT
FROM 
    KAYAK_UPGRADES ku
JOIN 
    CUSTOMER c ON ku.cust_id = c.cust_id
JOIN 
    KAYAKS k ON ku.kayak_id = k.kayak_id
JOIN 
    UPGRADES u ON ku.upgrade_id = u.upgrade_id
ORDER BY 
    c.cust_sname;
GO


-- QUESTION 6:

-- Variables to hold the data as we loop through
DECLARE @cust_id VARCHAR(10);
DECLARE @upgrade_work VARCHAR(50);
DECLARE @upgrade_amt DECIMAL(10,2);

-- picks up only the upgrades costing more than 50
DECLARE upgrade_cursor CURSOR FOR
    SELECT 
        ku.cust_id,
        u.upgrade_work,
        ku.kayak_upgrade_amt
    FROM 
        KAYAK_UPGRADES ku
    JOIN 
        UPGRADES u ON ku.upgrade_id = u.upgrade_id
    WHERE 
        ku.kayak_upgrade_amt > 50
    ORDER BY 
        ku.cust_id;

OPEN upgrade_cursor;

FETCH NEXT FROM upgrade_cursor INTO @cust_id, @upgrade_work, @upgrade_amt;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT 'CUSTOMER ID: ' + @cust_id;
    PRINT 'UPGRADE WORK: ' + @upgrade_work;
    PRINT 'UPGRADE AMOUNT: R ' + CAST(@upgrade_amt AS VARCHAR);
    PRINT '----------------------------------------';
    
    FETCH NEXT FROM upgrade_cursor INTO @cust_id, @upgrade_work, @upgrade_amt;
END;


CLOSE upgrade_cursor;
DEALLOCATE upgrade_cursor;
GO

/*
Q.6.2 Why I used an explicit cursor here:

So for this query I went with an explicit cursor instead of just a basic SELECT.
First reason - I need to format the output with those nice line breaks and labels
for each record, i can't really do that nicely with a standard SELECT statement.

Second reason is that the dataset is small (only upgrades over R50) so 
fetching row by row is not going to affect the performance at all, plus if later on we 
need to add more logic to each row - like maybe checking something else or 
calculating tax differently per customer - the structure is already there.

*/


-- QUESTION 7: 

DECLARE @customer_name VARCHAR(61);
DECLARE @kayak_type VARCHAR(50);
DECLARE @upgrade_work VARCHAR(50);
DECLARE @upgrade_date DATE;
DECLARE @upgrade_amt DECIMAL(10,2);
DECLARE @cust_id VARCHAR(10);
DECLARE @discount_amt DECIMAL(10,2);


DECLARE cust_cursor CURSOR FOR
    SELECT 
        c.cust_fname + ' ' + c.cust_sname,
        k.kayak_type,
        u.upgrade_work,
        ku.kayak_upgrade_date,
        ku.kayak_upgrade_amt,
        ku.cust_id
    FROM 
        KAYAK_UPGRADES ku
    JOIN 
        CUSTOMER c ON ku.cust_id = c.cust_id
    JOIN 
        KAYAKS k ON ku.kayak_id = k.kayak_id
    JOIN 
        UPGRADES u ON ku.upgrade_id = u.upgrade_id
    ORDER BY 
        ku.cust_id;

OPEN cust_cursor;

FETCH NEXT FROM cust_cursor INTO @customer_name, @kayak_type, @upgrade_work, 
                                 @upgrade_date, @upgrade_amt, @cust_id;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Only Philip Jackson (C121) gets the discount - everyone else pays full price
    IF @cust_id = 'C121'
        SET @discount_amt = @upgrade_amt * 0.10;
    ELSE
        SET @discount_amt = 0;
    
    -- Print out all the details for this upgrade
    PRINT 'CUSTOMER: ' + @customer_name;
    PRINT 'KAYAK TYPE: ' + @kayak_type;
    PRINT 'UPGRADE WORK: ' + @upgrade_work;
    PRINT 'UPGRADE DATE: ' + CONVERT(VARCHAR, @upgrade_date, 106);
    PRINT 'UPGRADE AMT: R ' + CAST(@upgrade_amt AS VARCHAR);
    
    -- Only show the discount line if there actually is one
    IF @discount_amt > 0
        PRINT 'DISCOUNT AMT: R ' + CAST(@discount_amt AS VARCHAR);
    
    PRINT '----------------------------------------';
    
    FETCH NEXT FROM cust_cursor INTO @customer_name, @kayak_type, @upgrade_work, 
                                     @upgrade_date, @upgrade_amt, @cust_id;
END;


CLOSE cust_cursor;
DEALLOCATE cust_cursor;
GO


-- QUESTION 8: 

-- Create a view that only shows customers whose address has "Summer" in it
CREATE VIEW vwCustUpgrades AS
SELECT 
    c.cust_fname + ', ' + c.cust_sname AS CUSTOMER,
    k.kayak_type AS KAYAK_TYPE,
    u.upgrade_work AS UPGRADE_WORK,
    c.cust_contact AS CONTACT
FROM 
    CUSTOMER c
JOIN 
    KAYAK_UPGRADES ku ON c.cust_id = ku.cust_id
JOIN 
    KAYAKS k ON ku.kayak_id = k.kayak_id
JOIN 
    UPGRADES u ON ku.upgrade_id = u.upgrade_id
WHERE 
    c.cust_address LIKE '%Summer%'
GO


SELECT * FROM vwCustUpgrades;
GO
