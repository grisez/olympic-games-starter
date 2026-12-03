# Olympic Participation Tracker

## Context

The **Olympic Participation Tracker** is an application designed to record and analyze countries' participation in the Olympic Games. It provides statistics on medals obtained by each country, helping users gain insights into historical performance. Although the application is currently in its early development stages, we aim to create a robust and user-friendly tool for Olympic enthusiasts.

## Technical Context

The application is built using **Angular 14.1** and relies on **npm** for package management. Angular offers a powerful framework for creating dynamic web applications, and npm simplifies the process of managing dependencies and scripts.

Summary:

- **NodeJS**: Tested with version 20.11.0
- **NPM**: Tested with version 10.2.4
- **NGINX**: Tested with version 1.27

## Getting Started

### Install dependencies

Run `npm i` in local development to install NodeJS dependencies. If you are installing the app on a CI environment prefer to use `npm ci`. you can also change npm cache directory to your working directory as following

```bash
npm ci --cache .npm --prefer-offline
```

## Development server

Run `ng serve` for a dev server. Navigate to `http://localhost:4200/`. The application will automatically reload if you change any of the source files.

### Build

Run `npm run build` to build the project. The build artifacts will be stored in the `dist/` directory.

### Test

To run tests and ensure the application's functionality, use the following command:

```bash
npm test
```

Our test suite covers critical components, ensuring stability and reliability.

To run the tests and gather their JUnit reports in `test-results/` (used by the CI):

```bash
./scripts/run-tests.sh
```

### Packaging

To package the application for distribution, run:

```bash
npm pack
```

This will create a distributable package containing the compiled code and necessary assets.

### Deploy on nginx

To deploy application on nginx web server with docker you can use nginx config located in the `nginx` folder. This one configure the root application folder in the `/app` folder.

After building the app copy the `dist/olympic-games-starter` folder to the root application folder in the docker image.

### Run with Docker

Requires Docker with Compose v2. The image builds the application with Node 22, as Angular 20 needs Node 20.19 or later, then serves `dist/olympic-games-starter/browser` with Nginx:

```bash
docker compose up -d --build
```

The application is then available at `http://localhost`. If port 80 is already in use, choose another one with the `FRONT_PORT` variable, in the shell or in a `.env` file next to `docker-compose.yml` (for example `FRONT_PORT=4300`, then `http://localhost:4300`).

### Publishing to GitLab Registry

To publish the application to a GitLab registry, follow these steps:

1. **Change Application Scope**:
   - Change the application scope for your new gitlab group. For example, if your repository url is `https://gitlab.com/your-gitlab-group-slug/olympic-games-starter` change the application name to `@your-gitlab-group-slug/olympic-games-starter`
   ```json
   {
      "name": "@your-gitlab-group-slug/olympic-games-starter",
      ...
   }
   ```
2. To publish, you need to create a file named `.npmrc` with the following content :

   ```ini
   @your-gitlab-group-slug:registry=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/packages/npm/
   //gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/packages/npm/:_authToken="${GITLAB_TOKEN}"
   ```

3. **Set Environment Variables**:
   - Ensure that the following environment variables are specified:
     - `GITLAB_PROJECT_ID`: The ID of your GitLab project.
     - `GITLAB_TOKEN`: Your GitLab deploy token.
4. **Execute the Publish Command**:
   ```bash
   npm publish
   ```
   This will publish the package to your GitLab registry.

## CI/CD

The GitHub Actions workflow `.github/workflows/ci.yml` is the same for the Angular and the Spring Boot applications: it detects the project type from the files of the repository.

| Job | Runs on | What it does |
| --- | --- | --- |
| `test` | every push and pull request | runs `scripts/run-tests.sh` and shows the JUnit report in the run |
| `build` | every push, once the tests pass | builds the Docker image and pushes it to `ghcr.io/<owner>/<repository>`, tagged `<branch>-<sha>`, `<branch>` and `sha-<sha>` |
| `release` | push on `main` | runs semantic-release, then tags the image already built with the version and `latest` |

Branches: work on `feature/*`, merged into `develop` by pull request; `develop` is merged into `main` to release.

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/): semantic-release reads them to compute the next version (`fix` → patch, `feat` → minor, `BREAKING CHANGE` → major), writes it in the project files and `CHANGELOG.md`, and creates the GitHub release. Its configuration is in `.releaserc.json`.
