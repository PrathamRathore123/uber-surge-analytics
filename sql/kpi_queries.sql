SELECT 
    zone,
    hour,
    total_requests,
    active_drivers,
    adjusted_ratio,

    CASE 
        WHEN adjusted_ratio <= 1 THEN 1.0
        WHEN adjusted_ratio <= 1.2 THEN 1.2
        WHEN adjusted_ratio <= 1.5 THEN 1.5
        WHEN adjusted_ratio <= 2 THEN 2.0
        ELSE 2.5
    END AS surge_multiplier,

    base_revenue,

    base_revenue * 
    CASE 
        WHEN adjusted_ratio <= 1 THEN 1.0
        WHEN adjusted_ratio <= 1.2 THEN 1.2
        WHEN adjusted_ratio <= 1.5 THEN 1.5
        WHEN adjusted_ratio <= 2 THEN 2.0
        ELSE 2.5
    END AS surged_revenue

FROM (
    SELECT 
        zone,
        hour,
        total_requests,
        active_drivers,
        base_revenue,

        CASE 
            WHEN hour BETWEEN 18 AND 22 THEN ratio * 1.5
            WHEN hour BETWEEN 7 AND 10 THEN ratio * 1.3
            ELSE ratio
        END AS adjusted_ratio

    FROM (
        SELECT 
            l.zone,
            t.hour,
            COUNT(*) AS total_requests,
            COUNT(DISTINCT f.driver_id) AS active_drivers,
            
            COUNT(*) / NULLIF(COUNT(DISTINCT f.driver_id), 0) AS ratio,

            SUM(f.fare_amount) AS base_revenue

        FROM fact_rides f
        JOIN dim_time_clean t ON f.time_id = t.time_id
        JOIN dim_location l ON f.location_id = l.location_id
        GROUP BY l.zone, t.hour
    ) base_data
) final_data;