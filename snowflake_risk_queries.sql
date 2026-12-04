-- Financial Analytics (BCB701) | Student: Balakrishna | USN: 1BY24CB400 | Roll No: 400
USE DATABASE RISK_DB;
USE SCHEMA PUBLIC;

-- 1. Verify uploaded portfolio simulation data (1,000 trading days)
SELECT * FROM DAILY_PORTFOLIO_RETURNS LIMIT 10;

-- 2. Summary Statistics & 95% / 99% Historical VaR (₹10,00,000 Portfolio)
SELECT 
    COUNT(*) AS trading_days,
    ROUND(AVG(pnl), 2) AS mean_daily_pnl_inr,
    ROUND(STDDEV(pnl), 2) AS daily_volatility_inr,
    ROUND(PERCENTILE_CONT(0.05) WITHIN GROUP (ORDER BY pnl) * -1, 2) AS hist_var_95_1d,
    ROUND(PERCENTILE_CONT(0.01) WITHIN GROUP (ORDER BY pnl) * -1, 2) AS hist_var_99_1d
FROM DAILY_PORTFOLIO_RETURNS;

-- 3. 99% Expected Shortfall (CVaR) & Roll No. 400 (h = 9 Days) Scaling
WITH var_cutoff AS (
    SELECT PERCENTILE_CONT(0.01) WITHIN GROUP (ORDER BY pnl) AS cutoff_99
    FROM DAILY_PORTFOLIO_RETURNS
)
SELECT 
    ROUND(AVG(p.pnl) * -1, 2) AS expected_shortfall_99_1d,
    ROUND(AVG(p.pnl) * -1 * SQRT(9), 2) AS expected_shortfall_99_9d
FROM DAILY_PORTFOLIO_RETURNS p, var_cutoff v
WHERE p.pnl <= v.cutoff_99;
