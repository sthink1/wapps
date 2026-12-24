# SQLite logical rehearsal of actual guarded DML, not MariaDB syntax/locking test.
import sqlite3,re
from pathlib import Path
root=Path('stepB_private/sql')
def db():
 c=sqlite3.connect(':memory:',isolation_level=None)
 c.executescript("""
 CREATE TABLE UsersT(UserID INTEGER PRIMARY KEY,UserName TEXT);
 INSERT INTO UsersT VALUES(40,'eg');
 CREATE TABLE etfCategoryT(etfCategoryID INTEGER PRIMARY KEY,category TEXT,UserID INT,TimeStamp TEXT);
 CREATE TABLE etfSymbolT(etfSymbolID INTEGER PRIMARY KEY,symbol TEXT,name TEXT,etfCategoryID INT,UserID INT,TimeStamp TEXT,listDate TEXT);
 CREATE TABLE etfActivityT(etfActivityID INTEGER PRIMARY KEY,UserEtfActivityID INT,UserID INT,etfCategoryID INT,etfSymbolID INT,TransactionType TEXT,TransactionDate TEXT,Shares NUMERIC,PurchaseCost NUMERIC,SalePrice NUMERIC,TimeStamp TEXT);
 CREATE TABLE UserSequenceT(UserID INT,TableName TEXT COLLATE NOCASE,NextID INT,PRIMARY KEY(UserID,TableName));
 CREATE TABLE AppT(AppID INT,AppKey TEXT,MinimumPlanID INT,CostCategory TEXT,Active INT,DevelopmentAvailable INT);
 INSERT INTO AppT VALUES(8,'etf_investing',2,'B',1,1);
 CREATE TABLE SubscriptionPlanT(PlanID INT,PlanName TEXT,Active INT);
 INSERT INTO SubscriptionPlanT VALUES(4,'Diamond',1);
 """)
 return c
def run(c,name,selected='wapps_production_v2'):
 text=(root/name).read_text();text=re.sub(r'(?m)^--.*$','',text)
 v={};last=0
 def sql(s):
  s=s.replace('`wapps_production_v2`.','').replace('DATABASE()',repr(selected)).replace('<=>','IS')
  s=re.sub(r'\bBINARY\s+', '',s);s=re.sub(r'@wa_\w+',lambda m:str(v.get(m[0],0)),s)
  s=s.replace('ROW_COUNT()',str(last))
  return s
 for st in text.split(';'):
  st=st.strip()
  if not st:continue
  if st.startswith('START TRANSACTION'):c.execute('BEGIN')
  elif st.startswith('SET @wa_finish_sql'):pass
  elif st.startswith('PREPARE') or st.startswith('DEALLOCATE'):pass
  elif st.startswith('EXECUTE'):c.execute('COMMIT' if v['@wa_final'] else 'ROLLBACK')
  elif st.startswith('SET time_zone'):pass
  elif st.startswith('SET @wa_'):
   # Multiple initial variables, or one scalar SQL expression.
   if re.fullmatch(r'SET @wa_\w+\s*=\s*-?\d+(?:,\s*@wa_\w+\s*=\s*-?\d+)*',st):
    for k,x in re.findall(r'(@wa_\w+)\s*=\s*(-?\d+)',st):v[k]=int(x)
   else:
    k,x=st[4:].split('=',1); x=sql(x.strip());x=re.sub(r'IF\((.*),1,0\)',r'CASE WHEN \1 THEN 1 ELSE 0 END',x)
    v[k.strip()]=c.execute('SELECT '+x).fetchone()[0]
  elif st.startswith(('INSERT','DELETE','UPDATE')):last=c.execute(sql(st)).rowcount
  elif st.startswith('SELECT'):pass
  else:raise AssertionError(st[:20])
 return v['@wa_final']
imp='etfService_eg_production_records.sql';rev='etfService_eg_production_records_rollback.sql';ent='etfService_production_entitlement_rollback.sql'
def counts(c):return [c.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0] for t in ['etfCategoryT','etfSymbolT','etfActivityT','UserSequenceT']]
c=db();assert run(c,imp)==1 and counts(c)==[1,5,5,1];assert c.execute('SELECT NextID FROM UserSequenceT').fetchone()==(5,)
assert run(c,imp)==0 and counts(c)==[1,5,5,1];assert run(c,rev)==1 and counts(c)==[0,0,0,0]
assert run(c,rev)==0;print('PASS: import 1/5/5/1, duplicate refused, exact reversal, repeated reversal refused')
for sql in ["UPDATE etfActivityT SET Shares=Shares+1 WHERE UserEtfActivityID=1","UPDATE UserSequenceT SET NextID=6","INSERT INTO etfSymbolT VALUES(999,'X','X',18,99,'x','x')","INSERT INTO etfActivityT VALUES(999,1,99,18,216,'BUY','x',1,1,NULL,'x')"]:
 c=db();assert run(c,imp)==1;c.execute(sql);before=counts(c);assert run(c,rev)==0 and counts(c)==before
print('PASS: modified record, advanced sequence, extra dependent symbol/activity all refuse rollback')
c=db();c.execute("INSERT INTO UserSequenceT VALUES(40,'ETFACTIVITYT',2)");assert run(c,imp)==0;assert counts(c)==[0,0,0,1]
c=db();assert run(c,imp,'wrong')==0 and counts(c)==[0,0,0,0]
assert run(c,ent,'wrong')==0;assert run(c,ent)==1;assert c.execute('SELECT MinimumPlanID,CostCategory,DevelopmentAvailable FROM AppT').fetchone()==(4,'D',0);assert run(c,ent)==0
print('PASS: existing sequence and wrong database guards; entitlement rollback only from activated state')
