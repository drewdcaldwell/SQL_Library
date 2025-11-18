-- Inner Join : Only Matching rows.
-- Left Join  : All rows from the left table, even if they don't match.
-- Right Join : All rows from the righter table.
-- Full Outer Join : All rows from both tables

-- Best Practices:
-- > Use aliases for better readability
-- > Check the join order, the first table is always your 'anchor' and the following joins depend on it
-- > Avoid cartesian products, always check your join ON conditions
-- > Consider performance, multiple joins can be expensive, indexes help.

WITH data AS( 
SELECT ith.tprod, ith.tclas, ith.twhs, ith.tqty, SUBSTR(tcom, LOCATE('00', tcom), 10) AS palID  
FROM lxf.ith ith 
inner join lxf.ili ili on ith.tprod = ili.lprod  
WHERE TRY_CAST(SUBSTR(ith.tcom, LOCATE('00', ith.tcom), 10) AS INT) IS NOT NULL AND(ith.tclas='U4') AND ith.twhs in('03','PO','Q3','Q5') AND ili.lid <> 'LZ' AND (ili.lopb - ili.lissu + ili.ladju + ili.lrct) <> 0 AND ili.lwhs in('03','Q3','PO','Q5')), 
data2 AS(SELECT data.tprod, data.tclas, rgpli.pipid , data.twhs,  SUM(data.tqty) AS LX_Qty, rgpli.piqty AS PalletFile_Qty, CAST(SUM(data.tqty)-rgpli.piqty AS DECIMAL(20, 3)) AS diff  
FROM data 
INNER JOIN lxrgf.rgpli rgpli ON rgpli.pipid = data.palID 
inner JOIN lxrgf.rgplh rgplh ON rgplh.phid = data.palID 
WHERE rgpli.piid = 'PL' AND rgplh.phfac in('TP','PO') AND rgplh.phsts not in(1, 3, 4, 7)
GROUP BY data.tprod, data.tclas, rgpli.pipid, data.twhs, rgpli.piqty)  
SELECT *  
FROM data2  
WHERE data2.diff<>0; 

select tclas from lxf.ith 





