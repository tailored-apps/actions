# actions

Shared GitHub Actions.

## publish-image

Builds a Docker image, stamps it with the release and pushes it. One step replaces choosing the tag, the OCI labels,
the registry login, `dotnet publish`, the build and the push.

```yaml
- uses: actions/checkout@v7
- uses: tailored-apps/actions/publish-image@v1
  with:
    image: acme/shop-api
    project: src/Shop.Api/Shop.Api.csproj   # .NET, published on the runner; leave out for other images
    dockerfile: Dockerfile.api
    username: ${{ secrets.DOCKERHUB_USERNAME }}
    password: ${{ secrets.DOCKERHUB_TOKEN }}
```

| Git ref | Tag | Version, e.g. |
|---|---|---|
| `main`, `master` | `latest` | `latest+04d92c9` |
| `develop` and other branches | the name, `/` as `-` | `develop+04d92c9` |
| `release/2.1` | `2.1` | `2.1+04d92c9` |
| tag `v1.2.3` | `1.2.3` | `1.2.3+04d92c9` |

Where the version ends up:

- **.NET with `project`:** in every module (`AssemblyInformationalVersion`), nothing to add.
- **.NET built inside the Dockerfile:** `ARG VERSION`, then
  `RUN env -u VERSION InformationalVersion="$VERSION" dotnet publish …`. Without `env -u VERSION` MSBuild reads the
  variable as the package version and fails with NETSDK1018.
- **Web apps:** `ARG VERSION` in the Dockerfile; pass it to the build, or write it to a file in the last stage so that
  a new commit does not repeat a cached build.
- **Image:** the OCI labels `version`, `revision`, `source`, `ref.name` and `created`.

Pull requests and builds without a password (forks, Dependabot) are built and not pushed; the output `pushed` says so.
Use `cache: 'true'` only when the Dockerfile runs something slow (`npm ci`, `apt-get`, `dotnet restore`). All inputs:
[`publish-image/action.yml`](publish-image/action.yml).
