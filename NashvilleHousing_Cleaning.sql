/*
Nashville Housing Data Cleaning Project
Goal: Transform raw housing data into a standardized format for analysis.
Skills used: Joins, CTE's, Window Functions, Aggregate Functions, Creating Views, Converting Data Types
*/

USE PortfolioProject;
GO

-----------------------------------------------------------------------------------------------
-- 1. Handling Import Errors & Standardizing Sale Price
-- Note: SalePrice was imported as NVARCHAR due to currency symbols.

-- Remove '$' and ',' then convert the column to FLOAT for numerical analysis
UPDATE dbo.NashvilleHousing
SET SalePrice = REPLACE(REPLACE(SalePrice, '$', ''), ',', '');

ALTER TABLE dbo.NashvilleHousing
ALTER COLUMN SalePrice FLOAT;

-----------------------------------------------------------------------------------------------
-- 2. Standardize Date Format
-- Creating a new Date column to remove unnecessary timestamp data

ALTER TABLE dbo.NashvilleHousing
Add SaleDateConverted Date;

UPDATE dbo.NashvilleHousing
SET SaleDateConverted = CONVERT(Date, SaleDate);

-----------------------------------------------------------------------------------------------
-- 3. Populate Property Address Data
-- Using a Self-Join to fill NULL addresses where the ParcelID matches a known address

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM dbo.NashvilleHousing a
JOIN dbo.NashvilleHousing b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL;

-----------------------------------------------------------------------------------------------
-- 4. Breaking out Address into Individual Columns (Address, City, State)

-- Breaking PropertyAddress using SUBSTRING and CHARINDEX
ALTER TABLE dbo.NashvilleHousing
Add PropertySplitAddress Nvarchar(255);

UPDATE dbo.NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 );

ALTER TABLE dbo.NashvilleHousing
Add PropertySplitCity Nvarchar(255);

UPDATE dbo.NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1 , LEN(PropertyAddress));

-- Breaking OwnerAddress using PARSENAME for easier multi-delimited splitting
ALTER TABLE dbo.NashvilleHousing
Add OwnerSplitAddress Nvarchar(255), 
    OwnerSplitCity Nvarchar(255), 
    OwnerSplitState Nvarchar(255);

UPDATE dbo.NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.') , 3),
    OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.') , 2),
    OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.') , 1);

-----------------------------------------------------------------------------------------------
-- 5. Change Y and N to Yes and No in "Sold as Vacant" field
-- Ensuring categorical consistency for better grouping in visualizations

UPDATE dbo.NashvilleHousing
SET SoldAsVacant = CASE 
	WHEN SoldAsVacant = 'Y' THEN 'Yes'
	WHEN SoldAsVacant = 'N' THEN 'No'
	ELSE SoldAsVacant
	END;

-----------------------------------------------------------------------------------------------
-- 6. Remove Duplicates
-- Using a CTE and ROW_NUMBER to identify and delete duplicate records

WITH RowNumCTE AS(
SELECT *,
	ROW_NUMBER() OVER (
	PARTITION BY ParcelID,
				 PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY UniqueID
				 ) row_num
FROM dbo.NashvilleHousing
)
DELETE
FROM RowNumCTE
WHERE row_num > 1;

-----------------------------------------------------------------------------------------------
-- 7. Delete Unused Columns
-- Final cleanup to remove redundant columns after transformations


ALTER TABLE dbo.NashvilleHousing
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress, SaleDate;

-- Final View of Cleaned Data
SELECT *
FROM dbo.NashvilleHousing;