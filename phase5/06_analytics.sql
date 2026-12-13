-- INSY 8311 | Rwanda Establishment Distribution and Employment Analysis System
-- Student: Mouminat Kampire | ID: 28538 | Group: C
-- Schema: MOUMINAT_PROJECT | Oracle 21c XE

-- 1. ROW_NUMBER: district position inside each province.
SELECT province_name,district_name,establishment_count,
 ROW_NUMBER() OVER(PARTITION BY province_name ORDER BY establishment_count DESC) district_position
FROM (
 SELECT p.province_name,d.district_name,COUNT(e.establishment_id) establishment_count
 FROM province p JOIN district d ON d.province_id=p.province_id
 LEFT JOIN establishment e ON e.district_id=d.district_id
 GROUP BY p.province_name,d.district_name
)
ORDER BY province_name,district_position;

-- 2. LAG: difference from the previous district in the national ranking.
SELECT district_name,establishment_count,
 LAG(establishment_count) OVER(ORDER BY establishment_count DESC) previous_count
FROM (
 SELECT d.district_name,COUNT(e.establishment_id) establishment_count
 FROM district d LEFT JOIN establishment e ON e.district_id=d.district_id
 GROUP BY d.district_name
)
ORDER BY establishment_count DESC;

-- 3. Running cumulative total by province.
SELECT province_name,establishment_count,
 SUM(establishment_count) OVER(ORDER BY establishment_count DESC
 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) running_total
FROM (
 SELECT p.province_name,COUNT(e.establishment_id) establishment_count
 FROM province p JOIN district d ON d.province_id=p.province_id
 LEFT JOIN establishment e ON e.district_id=d.district_id
 GROUP BY p.province_name
)
ORDER BY establishment_count DESC;

-- 4. RANK: economic activities by establishment count.
SELECT activity_name,establishment_count,
 RANK() OVER(ORDER BY establishment_count DESC) activity_rank
FROM (
 SELECT a.activity_name,COUNT(e.establishment_id) establishment_count
 FROM economic_activity a LEFT JOIN establishment e ON e.activity_id=a.activity_id
 GROUP BY a.activity_name
)
ORDER BY activity_rank;
