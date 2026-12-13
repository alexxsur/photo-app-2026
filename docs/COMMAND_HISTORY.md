# Command History and Reference

## Project setup commands

The commands in this section were reported as used to create and configure the
project. They are listed once, not as a chronological log, and their results
have not been verified. Generators are recorded for history and should not be
rerun as routine setup.

| Command | Purpose |
| --- | --- |
| `rbenv install 3.3.14` | Installs Ruby 3.3.14 using rbenv if it is not already installed. |
| `rbenv global 3.3.13` | Originally set the global Ruby version for the environment. The project's current version is recorded in `.ruby-version`. |
| `rbenv global` | Displays the global Ruby version. |
| `rbenv version` | Displays the active Ruby version and where it was selected. |
| `ruby -v` | Displays the Ruby interpreter version. |
| `rails new photo-app-2026` | Creates the Rails application. |
| `bundle install` | Installs the Ruby dependencies from the Gemfile. |
| `bundle update` | Updates dependencies to newer versions allowed by the Gemfile and rewrites `Gemfile.lock`; review and test the resulting dependency changes. |
| `bundle add stripe` | Adds the Stripe gem to the Gemfile and updates the bundle. |
| `rails generate controller welcome index` | Generates the welcome controller, view, and test; the root route is configured separately. |
| `rails generate model Payment email:string token:string user_id:integer` | Generates the initial payment model and migration; later migrations add the checkout fields. |
| `bin/rails generate devise:install` | Generates Devise's initial configuration. |
| `bin/rails generate devise User --confirmable` | Generates the Devise user model and migration; confirmation columns are provided by a separate migration in this project. |
| `bin/rails generate devise:views` | Generates Devise views for customization. |
| `bin/rails css:install:bootstrap` | Sets up Bootstrap through cssbundling-rails. |
| `rubocop` | Runs RuboCop to check Ruby code style. |
| `rubocop -a` | Runs RuboCop and automatically corrects offenses it can fix. |
| `bundle exec rubocop -a` | Runs RuboCop within the bundle and automatically corrects offenses it can fix; review the resulting changes. |

### Devise views

Devise stores its own views inside the gem. Rails uses those packaged views
when no matching application view exists. Running
`bin/rails generate devise:views` copies all available view groups into
`app/views/devise/` so they can be customized.

The generated view groups are:

| Group | Purpose |
| --- | --- |
| `sessions` | Sign-in forms. |
| `registrations` | Sign-up, account editing, and account deletion. |
| `passwords` | Password reset requests and password updates. |
| `confirmations` | Account confirmation instructions and confirmation form. |
| `unlocks` | Account unlock instructions and unlock form. |
| `mailer` | Email templates for confirmation, password reset, unlock, and account changes. |
| `shared` | Shared partials such as errors and links. |

Generate only the groups needed for the enabled Devise modules:

```sh
bin/rails generate devise:views -v sessions registrations
bin/rails generate devise:views -v passwords confirmations unlocks
bin/rails generate devise:views -v mailer shared
```

A separate `-v` command is not required: a single option accepts a complete
list of groups. Devise does not require application copies of these views;
only copy the groups that need customization. With multiple Devise models,
scoped views can be generated and enabled with `config.scoped_views = true`.

Official references:

- [Devise README: Configuring views](https://github.com/heartcombo/devise#configuring-views)
- [Devise Wiki](https://github.com/heartcombo/devise/wiki)
- [Devise Ruby documentation](https://www.rubydoc.info/gems/devise)
- [Devise view templates](https://github.com/heartcombo/devise/tree/main/app/views/devise)

Both `rubocop -a` and `bundle exec rubocop -a` apply automatic corrections;
review the resulting changes. `bundle exec` runs the RuboCop version resolved
by this project's Gemfile and lockfile. Without it, the shell runs the
`rubocop` executable found in `PATH`, which may be a globally installed version
or another version selected by the current environment.

The commands below are a reference for common development and maintenance
tasks. They are grouped by purpose and are not all required on every run.

## Setup and development

| Command | Purpose |
| --- | --- |
| `yarn install --frozen-lockfile` | Installs JavaScript dependencies without changing the lockfile. |
| `yarn build:css` | Compiles and prefixes the application's CSS. |
| `bin/setup --skip-server` | Installs Ruby dependencies and prepares the database without starting the server; it does not install JavaScript dependencies. |

## Stripe and credentials

The following commands were reported as used; their results have not been
verified. The `npx` and `stripe` invocations are alternatives, not steps that
all need to be run. Use test-mode credentials for local checkout and keep keys
and signing secrets out of source control.

| Command | Purpose |
| --- | --- |
| `bin/rails credentials:edit` | Opens encrypted Rails credentials in the configured editor. |
| `EDITOR=vim bin/rails credentials:edit` | Opens encrypted Rails credentials using Vim. |
| `stripe login` | Authenticates the locally installed Stripe CLI. |
| `npx @stripe/cli login` | Reported alternative invocation for Stripe CLI authentication; verify availability in the local environment. |
| `stripe listen --forward-to localhost:3000/stripe/webhooks` | Forwards Stripe events to the local webhook endpoint. |
| `npx @stripe/cli listen --forward-to localhost:3000/stripe/webhooks` | Reported alternative invocation to forward events; verify availability in the local environment. |
| `npx @stripe/cli listen --events checkout.session.completed,checkout.session.async_payment_succeeded --forward-to localhost:3000/stripe/webhooks` | Reported alternative invocation that forwards only the two supported Checkout events. |
| `stripe agent setup` | Reported Stripe CLI setup command; consult the installed CLI's help before use. |

Use the signing secret displayed by the active listener as the webhook secret
for local testing. Starting the listener is not a substitute for configuring
the Stripe test API key and completing the checkout flow.

## Database and tests

| Command | Purpose |
| --- | --- |
| `bin/rails db:prepare` | Creates and prepares the database if needed and applies pending migrations. |
| `rails db:migrate` | Applies pending database migrations. |
| `bin/rails db:migrate` | Applies pending database migrations using the project's Rails executable. |
| `bin/rails db:migrate:status` | Displays the status of database migrations. |
| `bin/rails test test/controllers/welcome_controller_test.rb test/integration/authentication_test.rb test/models/user_test.rb` | Runs the specified welcome, authentication, and user tests. |
| `bin/rails test` | Runs the Rails test suite. |
| `bin/rails db:test:prepare test` | Prepares the test database and runs the Rails tests. |

## Quality and security checks

| Command | Purpose |
| --- | --- |
| `bin/rails zeitwerk:check` | Checks whether application code can be eager-loaded by Zeitwerk. |
| `bundle show cssbundling-rails` | Displays the installed gem's location. |
| `bin/rubocop` | Checks Ruby code style. |
| `bin/brakeman --no-pager` | Runs static security analysis on the Rails application. |
| `bin/bundler-audit` | Checks Ruby dependencies for known vulnerabilities. |
| `bin/importmap audit` | Checks importmap JavaScript dependencies for known vulnerabilities. |
| `bin/ci` | Runs the configured local setup, lint, security, and test checks. |

## Start the application

| Command | Purpose |
| --- | --- |
| `bin/dev` | Starts the development server and CSS watcher. |
| `bundle exec mailcatcher --foreground --ip 127.0.0.1` | Runs MailCatcher in the foreground, bound to loopback, to capture development email for preview in its local inbox. |

## Deployment

Use Kamal only after replacing the example server and registry settings in
`config/deploy.yml` and configuring production secrets:

| Command | Purpose |
| --- | --- |
| `bin/kamal setup` | Performs the initial Kamal setup and deployment. |
| `bin/kamal deploy` | Builds and deploys a new application version with Kamal. |
