import os
import json
import pandas as pd
import boto3
from typing import Dict

def calcular_medias_por_ano_e_marca(df: pd.DataFrame) -> Dict[str, Dict[str, float]]:
    """
    Calcula o preço médio de veículos por ano do modelo e por marca.

    Args:
        df (pd.DataFrame): DataFrame contendo os dados da tabela FIPE.
                           Esperado ter as colunas 'anoModelo', 'marca', e 'valor'.

    Returns:
        Dict[str, Dict[str, float]]: Dicionário aninhado com o preço médio
                                     formatado como {ano: {marca: media}}.
    """
    # Remove valores nulos para garantir a integridade dos cálculos
    df_filtrado = df.dropna(subset=['anoModelo', 'marca', 'valor'])

    # Garante que 'valor' seja numérico, tratando possíveis erros
    df_filtrado['valor'] = pd.to_numeric(df_filtrado['valor'], errors='coerce')
    df_filtrado.dropna(subset=['valor'], inplace=True)
    
    # Converte 'anoModelo' para inteiro para ordenação correta
    df_filtrado['anoModelo'] = df_filtrado['anoModelo'].astype(int)

    # Agrupa por ano e marca, e calcula a média
    media_por_grupo = df_filtrado.groupby(['anoModelo', 'marca'])['valor'].mean().round(2)

    # Constrói o dicionário aninhado no formato de saída desejado
    resultado: Dict[str, Dict[str, float]] = {}
    for (ano, marca), media in media_por_grupo.items():
        ano_str = str(ano)
        if ano_str not in resultado:
            resultado[ano_str] = {}
        resultado[ano_str][marca] = media
    
    # Ordena o resultado final por ano (chave principal) e marca (chave secundária)
    resultado_ordenado: Dict[str, Dict[str, float]] = {}
    for ano in sorted(resultado.keys(), key=int):
        marcas = resultado[ano]
        marcas_ordenadas = dict(sorted(marcas.items()))
        resultado_ordenado[ano] = marcas_ordenadas

    return resultado_ordenado

def main():
    """
    Orquestra o processo:
    1. Lê as configurações de ambiente (buckets e arquivos).
    2. Baixa o CSV do S3.
    3. Processa os dados com pandas.
    4. Salva o JSON resultante no S3.
    """
    # --- 1. Leitura das variáveis de ambiente ---
    s3_bucket_input = os.getenv("S3_BUCKET_INPUT")
    s3_key_input_csv = os.getenv("S3_KEY_INPUT_CSV")
    s3_bucket_output = os.getenv("S3_BUCKET_OUTPUT")
    s3_key_output_json = os.getenv("S3_KEY_OUTPUT_JSON")

    if not all([s3_bucket_input, s3_key_input_csv, s3_bucket_output, s3_key_output_json]):
        raise ValueError("Variáveis de ambiente não configuradas. "
                         "Verifique S3_BUCKET_INPUT, S3_KEY_INPUT_CSV, "
                         "S3_BUCKET_OUTPUT, S3_KEY_OUTPUT_JSON.")

    print("Iniciando o processamento do arquivo FIPE...")
    s3_client = boto3.client("s3")

    # --- 2. Download do CSV do S3 e carregamento com Pandas ---
    try:
        print(f"Baixando o arquivo '{s3_key_input_csv}' do bucket '{s3_bucket_input}'...")
        response = s3_client.get_object(Bucket=s3_bucket_input, Key=s3_key_input_csv)
        # O 'body' da resposta é um stream, o pandas pode lê-lo diretamente
        df = pd.read_csv(response.get("Body"))
        print("Arquivo CSV carregado com sucesso.")
    except Exception as e:
        print(f"Erro ao baixar ou ler o arquivo CSV do S3: {e}")
        raise

    # --- 3. Processamento dos dados ---
    print("Calculando o preço médio por ano e marca...")
    medias = calcular_medias_por_ano_e_marca(df)
    print("Cálculo finalizado.")

    # --- 4. Upload do JSON para o S3 ---
    try:
        print(f"Enviando o arquivo JSON para '{s3_bucket_output}/{s3_key_output_json}'...")
        # Converte o dicionário para uma string JSON
        json_output = json.dumps(medias, ensure_ascii=False, indent=2)
        
        # Faz o upload para o S3
        s3_client.put_object(
            Bucket=s3_bucket_output,
            Key=s3_key_output_json,
            Body=json_output,
            ContentType='application/json'
        )
        print("Arquivo JSON enviado com sucesso para o S3.")
    except Exception as e:
        print(f"Erro ao enviar o arquivo JSON para o S3: {e}")
        raise

    print("Processamento concluído com sucesso!")

if __name__ == "__main__":
    main()


