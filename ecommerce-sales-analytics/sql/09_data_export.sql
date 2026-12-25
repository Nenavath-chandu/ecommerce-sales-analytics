-- Do not export raw customer records to GitHub. Use src/pipeline.py --export-only
-- to export the named aggregate queries under sql/analysis/ to docs/data/.
-- Local access to detailed RFM for targeting (not public portfolio output):
SELECT customer_id, recency_days, frequency, monetary,r_score,f_score,m_score,segment FROM v_rfm;
