# Use NVIDIA CUDA image if you want GPU support
FROM nvidia/cuda:12.2.0-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive

# ---- System packages ----
RUN apt-get update && apt-get install -y \
    curl \
    git \
    python3 \
    python3-pip \
    build-essential \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# ---- Install Ollama ----
RUN curl -fsSL https://ollama.com/install.sh | sh

# ---- Python packages for RAG + Streamlit ----
RUN pip3 install --no-cache-dir \
    streamlit \
    langchain \
    langchain-community \
    chromadb \
    pypdf \
    sentence-transformers

# ---- Create app directory ----
WORKDIR /app

# ---- Copy your Streamlit app ----
COPY app.py /app/app.py

# ---- Expose ports ----
# 8501 = Streamlit
# 11434 = Ollama API
EXPOSE 8501 11434

# ---- Startup script ----
CMD bash -c "\
ollama serve & \
sleep 5 && \
ollama pull qwen2.5:14b && \
streamlit run app.py --server.port=8501 --server.address=0.0.0.0 \
"
