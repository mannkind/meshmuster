DELETE FROM releases
 WHERE tag LIKE '%-preview%'
   AND stream_id IN (
       SELECT st.id FROM streams st JOIN sources so ON so.id = st.source_id
        WHERE so.slug IN ('otafix-mikecarper', 'otafix-oltaco'));
