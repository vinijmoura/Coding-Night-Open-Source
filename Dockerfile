# Build stage
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy project file and restore dependencies
COPY src/MinimalApi/MinimalApi.csproj MinimalApi/
RUN dotnet restore MinimalApi/MinimalApi.csproj

# Copy source code and build
COPY src/MinimalApi/ MinimalApi/
WORKDIR /src/MinimalApi
RUN dotnet build MinimalApi.csproj -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish MinimalApi.csproj -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

# Copy published files
COPY --from=publish /app/publish .

ENTRYPOINT ["dotnet", "MinimalApi.dll"]
