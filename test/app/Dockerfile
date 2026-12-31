FROM mcr.microsoft.com/dotnet/runtime:11.0
ARG VERSION
ENV VERSION=$VERSION
WORKDIR /app
COPY . .
ENTRYPOINT ["dotnet", "app.dll"]
