# Zikola Dockerized Full-Stack Application

A containerized full-stack application built with **Node.js**, **Express**, **PostgreSQL**, **Nginx**, and **Docker**.

## Architecture

Frontend → Nginx → Port 80  
Backend → Node.js / Express → Port 3001  
Database → PostgreSQL → Port 5432

---

## Services

| Service | Technology | Port |
|----------|-----------|------|
| Frontend | Nginx | 80 |
| Backend | Node.js / Express | 3001 |
| Database | PostgreSQL | 5432 |

---

## Project Structure

```bash
zikola/
│── frontend/
│   ├── Dockerfile
│   ├── nginx.conf
│   └── index.html
│
│── backend/
│   ├── Dockerfile
│   ├── server.js
│   ├── package.json
│   └── init.sql
│
│── docker-compose.yml
│── README.md
