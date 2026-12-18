import psycopg2

pw = open('/tmp/sbpass.txt').read().strip()
c = psycopg2.connect(host='aws-1-eu-west-1.pooler.supabase.com', port=5432,
                     user='postgres.vnmduicexhoyoeegdtzx', password=pw, dbname='postgres',
                     sslmode='require', connect_timeout=20)
cur = c.cursor()
cur.execute("""
  select title, total, kind, status, local_id, created_at
  from public.orders
  where user_id = '192af4c7-ad49-4656-8768-f3dd7a4fe53c'
  order by created_at desc limit 3
""")
for r in cur.fetchall():
    print(r)
cur.execute("select count(*) from public.orders where user_id='192af4c7-ad49-4656-8768-f3dd7a4fe53c'")
print('total orders for the demo user:', cur.fetchone()[0])
