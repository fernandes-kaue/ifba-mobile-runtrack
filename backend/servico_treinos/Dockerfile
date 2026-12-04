FROM python:3.12-slim

WORKDIR /servico

COPY requirements.txt /servico/
RUN pip3 install --no-cache-dir -r requirements.txt

COPY src /servico/src

EXPOSE 5051

CMD ["python3", "src/servico.py"]

