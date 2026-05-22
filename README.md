frontend: http://localhost
backend: http://localhost:3001

#service:

frontend p:80 nginx
backend p:3000 node.js
database p:5432 postgress


enviroment-db:
postgress-user---database user
postgress-password----database password
postgress-db----database name

#api-end-point
'GET /api/health'-health-check
 'GET /api/items'-list-all-items
 'post /api/items'-creat-new-item