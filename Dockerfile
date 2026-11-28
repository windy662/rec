FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip config set global.index-url https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple
RUN pip install --no-cache-dir -r requirements.txt

COPY backend backend
COPY frontend frontend
COPY scripts scripts

# 替换镜像源，并安装所需的包
RUN sed -i 's/deb.debian.org/mirrors.aliyun.com/g' /etc/apt/sources.list.d/debian.sources && \
    apt-get update && \
    apt-get install -y coreutils

# 创建用户、目录并设置权限
RUN useradd -m app && mkdir -p runtime && chown -R app:app /app

# 切换到 app 用户（必须单独一行）
USER app

# 暴露端口（必须单独一行）
EXPOSE 8000

# 启动命令
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000"]