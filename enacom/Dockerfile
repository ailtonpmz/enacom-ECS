# Image slim para python.
FROM python:3.9-slim

# Set the working directory in the container
WORKDIR /app

# Copy the requirements file into the container at /app
COPY requirements.txt .

# Install any needed packages specified in requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# Copy the content of the local src directory to the working directory
COPY processa_preco_medio.py .

# Criar um usuário não-root para executar a aplicação como medida de segurança.
RUN adduser --disabled-password --gecos "" --uid 10001 app && chown -R app /app
USER app

# Command to run the application
CMD ["python", "processa_preco_medio.py"]
