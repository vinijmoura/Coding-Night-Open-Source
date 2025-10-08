# Coding-Night-Open-Source
Open Source para inicializacao de projeto .NET

## Descrição do Projeto

Este é um projeto .NET 9 com uma Minimal API baseada em ASP.NET Core, containerizada com Docker e configurada para deploy automático no Azure Web App for Containers através do GitHub Actions.

## Estrutura do Projeto

```
Coding-Night-Open-Source/
├── .github/
│   └── workflows/
│       └── azure-deploy.yml        # Workflow do GitHub Actions
├── src/
│   └── MinimalApi/
│       ├── Program.cs              # Código principal da API
│       ├── MinimalApi.csproj       # Arquivo de projeto .NET
│       ├── appsettings.json        # Configurações da aplicação
│       └── appsettings.Development.json
├── Dockerfile                      # Dockerfile baseado em .NET 9
├── .gitignore                      # Arquivo de exclusões do Git
└── README.md                       # Este arquivo
```

## Tecnologias Utilizadas

- **.NET 9.0** - Framework principal
- **ASP.NET Core** - Framework web para a Minimal API
- **Docker** - Containerização
- **Azure Container Registry (ACR)** - Registro de imagens Docker
- **Azure Web App for Containers** - Hospedagem da aplicação
- **GitHub Actions** - CI/CD

## Pré-requisitos

- [.NET 9 SDK](https://dotnet.microsoft.com/download/dotnet/9.0)
- [Docker](https://www.docker.com/get-started)
- Conta no [Azure](https://azure.microsoft.com/)
- Conta no [GitHub](https://github.com/)

## Executando Localmente

### Executar com .NET CLI

```bash
cd src/MinimalApi
dotnet run
```

A API estará disponível em `http://localhost:8080`

### Executar com Docker

```bash
# Build da imagem
docker build -t minimalapi .

# Executar o container
docker run -p 8080:8080 minimalapi
```

## Endpoints da API

### GET /weatherforecast
Retorna uma lista de previsões do tempo.

**Exemplo de resposta:**
```json
[
  {
    "date": "2024-01-09",
    "temperatureC": 15,
    "summary": "Mild",
    "temperatureF": 59
  }
]
```

### GET /openapi (Development only)
Retorna a especificação OpenAPI da aplicação.

## Configuração do Azure

### 1. Azure Container Registry (ACR)

```bash
# Criar um resource group
az group create --name myResourceGroup --location eastus

# Criar um Azure Container Registry
az acr create --resource-group myResourceGroup \
  --name myContainerRegistry --sku Basic

# Habilitar admin user
az acr update --name myContainerRegistry --admin-enabled true

# Obter credenciais
az acr credential show --name myContainerRegistry
```

### 2. Azure Web App for Containers

```bash
# Criar um App Service Plan
az appservice plan create --name myAppServicePlan \
  --resource-group myResourceGroup \
  --sku B1 --is-linux

# Criar Web App for Containers
az webapp create --resource-group myResourceGroup \
  --plan myAppServicePlan --name myWebApp \
  --deployment-container-image-name myContainerRegistry.azurecr.io/minimalapi:latest

# Configurar credenciais do ACR no Web App
az webapp config container set --name myWebApp \
  --resource-group myResourceGroup \
  --docker-custom-image-name myContainerRegistry.azurecr.io/minimalapi:latest \
  --docker-registry-server-url https://myContainerRegistry.azurecr.io \
  --docker-registry-server-user <username> \
  --docker-registry-server-password <password>

# Configurar porta do container
az webapp config appsettings set --resource-group myResourceGroup \
  --name myWebApp --settings WEBSITES_PORT=8080
```

## Configuração do GitHub Actions

### Secrets necessários no GitHub

Configure os seguintes secrets no seu repositório GitHub (Settings > Secrets and variables > Actions):

1. **ACR_USERNAME**: Username do Azure Container Registry
2. **ACR_PASSWORD**: Password do Azure Container Registry
3. **AZURE_CREDENTIALS**: Credenciais do Azure no formato JSON

Para obter as credenciais do Azure:

```bash
az ad sp create-for-rbac --name "myApp" --role contributor \
  --scopes /subscriptions/{subscription-id}/resourceGroups/{resource-group} \
  --sdk-auth
```

### Variáveis de ambiente no workflow

Edite o arquivo `.github/workflows/azure-deploy.yml` e configure:

- `AZURE_WEBAPP_NAME`: Nome do seu Azure Web App
- `ACR_LOGIN_SERVER`: URL do seu Azure Container Registry (ex: myregistry.azurecr.io)

## Pipeline de CI/CD

O workflow do GitHub Actions executa automaticamente quando há push na branch `main`:

1. **Build and Push**: 
   - Faz checkout do código
   - Configura o Docker Buildx
   - Autentica no Azure Container Registry
   - Constrói a imagem Docker
   - Faz push da imagem com tags `latest` e `{commit-sha}`

2. **Deploy**:
   - Autentica no Azure
   - Faz deploy da imagem no Azure Web App for Containers
   - Realiza logout do Azure

## Dockerfile

O Dockerfile usa uma abordagem multi-stage:

1. **Build stage**: Usa `mcr.microsoft.com/dotnet/sdk:9.0` para compilar o projeto
2. **Publish stage**: Publica a aplicação em modo Release
3. **Runtime stage**: Usa `mcr.microsoft.com/dotnet/aspnet:9.0` (imagem menor) para executar a aplicação

A aplicação é configurada para escutar na porta 8080, que é o padrão do Azure Web App for Containers.

## Monitoramento e Logs

Você pode visualizar os logs da aplicação no Azure:

```bash
# Logs em tempo real
az webapp log tail --name myWebApp --resource-group myResourceGroup

# Download de logs
az webapp log download --name myWebApp --resource-group myResourceGroup
```

## Troubleshooting

### Problema: Container não inicia no Azure
- Verifique se a variável `WEBSITES_PORT=8080` está configurada
- Confirme que o ACR tem permissões corretas
- Verifique os logs do container

### Problema: GitHub Actions falha no push
- Verifique se os secrets estão configurados corretamente
- Confirme que o ACR admin user está habilitado
- Verifique as permissões do service principal

## Contribuindo

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## Licença

Este projeto é open source e está disponível para uso educacional e comercial.

## Autor

Coding Night Community

## Recursos Adicionais

- [Documentação .NET 9](https://learn.microsoft.com/dotnet/core/whats-new/dotnet-9)
- [Minimal APIs Overview](https://learn.microsoft.com/aspnet/core/fundamentals/minimal-apis)
- [Docker Documentation](https://docs.docker.com/)
- [Azure Web Apps](https://docs.microsoft.com/azure/app-service/)
- [GitHub Actions](https://docs.github.com/actions)
