SELECT [UniqueID ]
      ,[ParcelID]
      ,[LandUse]
      ,[PropertyAddress]
      ,[SaleDate]
      ,[SalePrice]
      ,[LegalReference]
      ,[SoldAsVacant]
      ,[OwnerName]
      ,[OwnerAddress]
      ,[Acreage]
      ,[TaxDistrict]
      ,[LandValue]
      ,[BuildingValue]
      ,[TotalValue]
      ,[YearBuilt]
      ,[Bedrooms]
      ,[FullBath]
      ,[HalfBath]
      ,[saledateconverted]
  FROM [DataCleaning].[dbo].[nashvillehousing]

  select * 
  from DataCleaning.dbo.nashvillehousing

  select saledate, convert(date,saledate)
  from nashvillehousing

  update nashvillehousing
  set saledate = saledateconverted

  alter table nashvillehousing 
  add saledate date;

    select * 
  from DataCleaning.dbo.nashvillehousing

  ALTER TABLE NashvilleHousing
Add SaleDateConverted Date;
  
  Update NashvilleHousing
SET SaleDateConverted = CONVERT(Date,SaleDate)

Alter table nashvillehousing
set saledate = saledateconverted

select propertyaddress
from nashvillehousing
where propertyaddress is null

select *
from nashvillehousing
--where propertyaddress is null
order by parcelid 


select a.parcelid, a.propertyaddress, b.parcelid, b.propertyaddress, ISNULL(a.propertyaddress,b.propertyaddress)
from nashvillehousing a
join nashvillehousing b
on a.parcelid = b.parcelid
and a.uniqueid <> b.uniqueid
where a.propertyaddress is null

update a 
set propertyaddress = ISNULL(a.propertyaddress,b.propertyaddress)
from nashvillehousing a
join nashvillehousing b
on a.parcelid = b.parcelid
and a.uniqueid <> b.uniqueid
where a.propertyaddress is null

select 
substring(propertyaddress,1 , charindex(',', propertyaddress) -1) as address
from nashvillehousing

select
SUBSTRING(propertyaddress,1 , charindex(',', propertyaddress) -1) as address,
SUBSTRING(propertyaddress, charindex(',', propertyaddress) +1, len(propertyaddress)) as address
from nashvillehousing

alter table nashvillehousing
add propertysplitaddress nvarchar(255)

update nashvillehousing
set propertysplitaddress = SUBSTRING(propertyaddress,1 , charindex(',', propertyaddress) -1)

alter table nashvillehousing
add propertysplitcity nvarchar(255)

update nashvillehousing
set propertysplitcity = SUBSTRING(propertyaddress, charindex(',', propertyaddress) +1, len(propertyaddress))

select *
from nashvillehousing

select owneraddress
from nashvillehousing

select 
substring(OwnerAddress,1 , charindex(',', OwnerAddress) -1) as address
from nashvillehousing

select
SUBSTRING(OwnerAddress,1 , charindex(',', OwnerAddress) -1) as address,
SUBSTRING(OwnerAddress, charindex(',', OwnerAddress) +1, len(OwnerAddress)) as address
from nashvillehousing

alter table nashvillehousing
add ownersplitaddress nvarchar(255)

update nashvillehousing 
set ownersplitaddress = SUBSTRING(OwnerAddress,1 , charindex(',', OwnerAddress) -1)

alter table nashvillehousing 
add ownersplitcity nvarchar(255)

update nashvillehousing
set ownersplitcity = SUBSTRING(OwnerAddress, charindex(',', OwnerAddress) +1, len(OwnerAddress)) 

select 
PARSENAME(replace(owneraddress, ',', '.') ,3),
PARSENAME(replace(owneraddress, ',', '.') ,2),
PARSENAME(replace(owneraddress, ',', '.') ,1)
from nashvillehousing

alter table nashvillehousing
add owneraddressnum nvarchar(255);

update nashvillehousing
set owneraddressnum = PARSENAME(replace(owneraddress, ',', '.') ,3);


alter table nashvillehousing
add owneraddresscity nvarchar(255);

update nashvillehousing
set owneraddresscity = PARSENAME(replace(owneraddress, ',', '.') ,2);


alter table nashvillehousing
add ownerstate nvarchar(255);

update nashvillehousing
set ownerstate = PARSENAME(replace(owneraddress, ',', '.') ,1);

select * 
from nashvillehousing

select distinct soldasvacant, count(soldasvacant)
from nashvillehousing
group by SoldAsVacant  
order by 2

select soldasvacant,
CASE when soldasvacant = 'Y' then 'Yes'
     when soldasvacant = 'N' then 'No'
     else soldasvacant 
end
AS NEWSOLD
     from nashvillehousing

     SELECT DISTINCT NEWSOLD
     from nashvillehousing

     alter table nashvillehousing
add NEWSOLD nvarchar(255)

update nashvillehousing
set NEWSOLD = CASE when soldasvacant = 'Y' then 'Yes'
     when soldasvacant = 'N' then 'No'
     else soldasvacant 
end

update nashvillehousing
set SoldAsVacant = CASE when soldasvacant = 'Y' then 'Yes'
     when soldasvacant = 'N' then 'No'
     else soldasvacant 
end


SELECT *, 
row_number() over (
partition by parcelid,
             propertyaddress,
             saleprice,
             saledateconverted,
             legalreference
             order by uniqueid) row_num
FROM nashvillehousing
order by ParcelID


select row_number() over (
partition by parcelid,
             propertyaddress,
             saleprice,
             saledateconverted,
             legalreference
             order by uniqueid) as row_num
from nashvillehousing

alter table nashvillehousing
add row_num int

update nashvillehousing
set row_num = row_number() over (
partition by parcelid,
             propertyaddress,
             saleprice,
             saledateconverted,
             legalreference
             order by uniqueid, row_num)
from nashvillehousing


WITH RowNumCTE AS(
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID,
                         PropertyAddress,
                         SalePrice,
                         SaleDateconverted,
                         LegalReference
            ORDER BY
                UniqueID
        ) AS row_num 
    FROM NashvilleHousing
)

DELETE
FROM RowNumCTE
WHERE row_num > 1;



WITH RankedData AS (
    SELECT
        UniqueID, 
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDateconverted, LegalReference
            ORDER BY UniqueID
        ) AS CalculatedRowNum
    FROM NashvilleHousing
)

UPDATE nh
SET nh.row_num = rd.CalculatedRowNum
FROM NashvilleHousing nh
INNER JOIN RankedData rd ON nh.UniqueID = rd.UniqueID;

select distinct row_num, count(row_num)
from nashvillehousing
group by row_num