-- Create dvddw.fact_daily_customer_activity table
CREATE TABLE dvddw.fact_daily_customer_activity (
    customer_activity_fact_id SERIAL PRIMARY KEY,
    date_key INT NOT NULL,
    customer_key INT NOT NULL,
    total_rentals_day INT NOT NULL DEFAULT 0, -- ZERO because it's and INTEGER.....
    total_payments_day NUMERIC(5,2) NOT NULL DEFAULT 0.00,
  --created_at DATE DEFAULT TIMESTAMP

    -- foreign key constraints (FACT TABLES always have r/ship with DIM tables......)
    FOREIGN KEY (date_key) REFERENCES dvddw.dim_date(date_key),
    FOREIGN KEY (customer_key) REFERENCES dvddw.dim_customer(customer_key),
    UNIQUE(date_key, customer_key) --It can be added ABOVE as well AND it's like just adding A COMPOSITE KEY....
    );

-- Populate dvddw.fact_daily_customer_activity
INSERT INTO dvddw.fact_daily_customer_activity (
    date_key, customer_key, total_rentals_day, total_payments_day
	-- IN DW we also ADD created_at COLUMN as SHOWN ABOVE....
	
)
SELECT 
	TO_CHAR(r.rental_date, 'YYYYMMDD')::INT AS date_key,
    dc.customer_key,
    COUNT(r.rental_id) AS total_rentals_day,
    CASE 
    	WHEN SUM(p.amount) IS NULL THEN 0.00
		ELSE SUM(p.amount)
	END AS total_payments_day
FROM
    public.rental AS r
JOIN 
    dvddw.dim_customer AS dc ON r.customer_id = dc.customer_id
LEFT JOIN
	-- public.payment AS p USING(rental_id) bcos we're usng more than 2 tables, to avoid confusing it with the dim_customer table....
    public.payment AS p ON r.rental_id = p.rental_id 
        AND TO_CHAR(p.payment_date, 'YYYYMMDD')::INT = TO_CHAR(r.rental_date, 'YYYYMMDD')::INT
GROUP BY
    date_key, dc.customer_key
	--Can't use WHERE & ALIAS on groupby can ONLY use HAVING
ORDER BY 
    date_key, dc.customer_key;