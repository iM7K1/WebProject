FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends iputils-ping && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN rm -f bank.db && mkdir -p /opt/secret_9f3a1c \
 && echo "FLAG{command_injection_gives_you_a_shell}" > /opt/secret_9f3a1c/rce_flag.txt
ENV HOST=0.0.0.0 PORT=5000
EXPOSE 5000
CMD ["python", "app.py"]
