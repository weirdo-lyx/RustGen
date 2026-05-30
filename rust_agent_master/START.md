# Start Guide

这个项目现在的正式启动入口是：

```bash
./venv/bin/python app.py
```

主服务默认监听：

```text
http://127.0.0.1:5000
```

登录页：

```text
http://127.0.0.1:5000/login
```

状态页：

```text
http://127.0.0.1:5000/api/status
```

## 配置文件

以后主要只改项目根目录这一份：

- [`.env`](/home/lyx/research/TS/rust-agent/rust_agent_master/.env)

最常改的配置：

```env
APP_HOST=0.0.0.0
APP_PORT=5000
APP_DEBUG=true

DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=postgres
DB_USER=postgres
DB_PASSWORD=12345678

SPARK_API_KEY=你的key
SPARK_BASE_URL=https://spark-api-open.xf-yun.com/v1
SPARK_MODEL=lite
SPARK_MODEL_DISPLAY=Spark Lite
```

数据库初始化 SQL 统一放在这里：

- [`db/sql/README.md`](/home/lyx/research/TS/rust-agent/rust_agent_master/db/sql/README.md)
- [`db/sql/schema`](/home/lyx/research/TS/rust-agent/rust_agent_master/db/sql/schema)
- [`db/sql/data`](/home/lyx/research/TS/rust-agent/rust_agent_master/db/sql/data)

## 本地启动

1. 进入项目目录

```bash
cd /home/lyx/research/TS/rust-agent/rust_agent_master
```

2. 启动数据库

```bash
docker start rust-agent-postgres
```

3. 启动服务

```bash
./venv/bin/python app.py
```
cd /root/develop/rust-agent/rust_agent_master
fuser -k -n tcp 5000 2>/dev/null || true
nohup env APP_PORT=5000 ./venv/bin/python3 app.py > logs/web_5000.log 2>&1 &
4. 浏览器访问

```text
http://127.0.0.1:5000/login
```

## 本地停止

前台运行时，直接在终端按：

```bash
Ctrl+C
```

如果你开了数据库容器，也可以按需停止：

```bash
docker stop rust-agent-postgres
```

## 服务器临时启动

适合先验证服务能不能跑起来。

1. 进入项目目录

```bash
cd /home/lyx/research/TS/rust-agent/rust_agent_master
```

2. 启动数据库

```bash
docker start rust-agent-postgres
```

3. 后台启动服务

```bash
chmod +x deploy/nohup/*.sh
./deploy/nohup/start.sh
```

4. 查看日志

```bash
tail -f logs/web_5000.log
```

5. 停止服务

```bash
./deploy/nohup/stop.sh
重启服务```
root/develop/rust-agent/rust_agent_master
./deploy/nohup/restart.sh
## 服务器正式启动

推荐使用 `systemd` 托管，优势是：

- 可以开机自启
- 进程异常退出后自动重启
- 管理命令统一
- 日志可以直接用 `journalctl` 看

仓库里已经提供了 service 模板：

- [`deploy/systemd/rust-agent.service`](/home/lyx/research/TS/rust-agent/rust_agent_master/deploy/systemd/rust-agent.service)
- [`deploy/systemd/install_systemd_service.sh`](/home/lyx/research/TS/rust-agent/rust_agent_master/deploy/systemd/install_systemd_service.sh)

### 安装步骤

1. 推荐直接用安装脚本

默认会自动使用：

- 当前登录用户作为 `APP_USER`
- 当前登录用户组作为 `APP_GROUP`
- 当前仓库根目录作为 `APP_DIR`

直接执行：

```bash
cd /home/lyx/research/TS/rust-agent/rust_agent_master
chmod +x deploy/systemd/install_systemd_service.sh
./deploy/systemd/install_systemd_service.sh
```

如果你要指定服务器用户、用户组、部署目录：

```bash
APP_USER=www-data APP_GROUP=www-data APP_DIR=/srv/rust-agent ./deploy/systemd/install_systemd_service.sh
```

脚本会自动：

- 根据模板生成 service 文件
- 复制到 `/etc/systemd/system/rust-agent.service`
- 执行 `systemctl daemon-reload`

2. 设置开机自启

```bash
sudo systemctl enable rust-agent
```

3. 启动服务

```bash
sudo systemctl start rust-agent
```

4. 查看状态

```bash
sudo systemctl status rust-agent
```

5. 查看日志

```bash
journalctl -u rust-agent -f
```

### 常用命令

启动：

```bash
sudo systemctl start rust-agent
```

停止：

```bash
sudo systemctl stop rust-agent
```

重启：

```bash
sudo systemctl restart rust-agent
```

查看状态：

```bash
sudo systemctl status rust-agent
```

查看实时日志：

```bash
journalctl -u rust-agent -f
```

## 修改配置后怎么生效

如果你改了 [`.env`](/home/lyx/research/TS/rust-agent/rust_agent_master/.env)，需要重启服务。

本地前台启动：

```bash
Ctrl+C
./venv/bin/python app.py
```

`nohup` 方式：

```bash
pkill -f "python app.py"
nohup ./venv/bin/python app.py > app.log 2>&1 &
```

`systemd` 方式：

```bash
sudo systemctl restart rust-agent
```

## 常见排查

### 1. 页面打不开

先看服务是否启动：

```bash
curl http://127.0.0.1:5000/api/status
```

### 2. 数据库连不上

确认容器是否在运行：

```bash
docker ps
```

如果没起来：

```bash
docker start rust-agent-postgres
```

### 3. 改了 `.env` 没生效

大多数情况是服务没有重启。

### 4. 服务器对外访问不了

检查：

- 云服务器安全组
- 系统防火墙
- 是否反向代理到 `127.0.0.1:5000`

如果要对外正式提供服务，建议再加一层 `nginx` 反向代理。




# nohup 启停脚本用法

## 1. 进入项目根目录

```bash
cd /root/develop/rust-agent/rust_agent_master
```

## 2. 第一次使用：给脚本执行权限

```bash
chmod +x deploy/nohup/*.sh
```

## 3. 常用命令

### 启动（单进程：只启动主服务 app.py，推荐）

```bash
./deploy/nohup/start.sh
```

默认：
- 端口：`APP_PORT=5000`
- 监听：`APP_HOST=0.0.0.0`
- 日志：`logs/web_5000.log`
- PID：`run/web.pid`

自定义端口/监听：

```bash
APP_PORT=5000 APP_HOST=0.0.0.0 ./deploy/nohup/start.sh
```

### 启动（双进程：主服务 + memory_mentor）

```bash
MODE=dual MEMORY_MENTOR_PORT=9998 ./deploy/nohup/start.sh
```

日志：
- 主服务：`logs/web_${APP_PORT}.log`
- memory_mentor：`logs/memory_mentor_${MEMORY_MENTOR_PORT}.log`

PID：
- 主服务：`run/web.pid`
- memory_mentor：`run/memory_mentor.pid`

### 停止

```bash
./deploy/nohup/stop.sh
```

### 重启（改完代码最常用）

```bash
./deploy/nohup/restart.sh
```

### 查看是否在跑

```bash
./deploy/nohup/status.sh
```

## 4. 看日志

```bash
tail -f logs/web_5000.log
```

双进程时：

```bash
tail -f logs/memory_mentor_9998.log
```

