FROM mcr.microsoft.com/dotnet/sdk:10.0.402 AS build
WORKDIR /src
COPY backend/Mergen.Api/Mergen.Api.csproj ./Mergen.Api/
RUN dotnet restore Mergen.Api/Mergen.Api.csproj
COPY backend/Mergen.Api/ ./Mergen.Api/
RUN dotnet publish Mergen.Api/Mergen.Api.csproj -c Release --no-restore -o /out /p:UseAppHost=false
FROM mcr.microsoft.com/dotnet/aspnet:10.0.13
WORKDIR /app
COPY --from=build /out .
ENV ASPNETCORE_HTTP_PORTS=8080
USER 1654
EXPOSE 8080
ENTRYPOINT ["dotnet", "Mergen.Api.dll"]
