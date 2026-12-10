# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0-noble@sha256:cf3f65c82e25016f002204a1940137934f5a368b4fa7084b6b744b08a4832eff AS build
ARG GIT_COMMIT=unknown
WORKDIR /src
COPY Quadrant.slnx ./
COPY src/Quadrant.RulesEngine/Quadrant.RulesEngine.csproj src/Quadrant.RulesEngine/
COPY src/Quadrant.Server/Quadrant.Server.csproj src/Quadrant.Server/
RUN dotnet restore src/Quadrant.Server/Quadrant.Server.csproj
COPY src/ src/
RUN sed -i "s/const CLIENT_BUILD_ID = 'development';/const CLIENT_BUILD_ID = '${GIT_COMMIT}';/" src/Quadrant.Server/wwwroot/js/game.js \
    && dotnet publish src/Quadrant.Server/Quadrant.Server.csproj -c Release -o /app/publish \
        -p:InformationalVersion=${GIT_COMMIT} \
        -p:IncludeSourceRevisionInInformationalVersion=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble@sha256:e4f02c02f087efd118ac2d279306df7ef2c686945dd9e42e53a5666564830cd7 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
EXPOSE 5180
ENV ASPNETCORE_URLS=http://+:5180
ENTRYPOINT ["dotnet", "Quadrant.Server.dll"]
