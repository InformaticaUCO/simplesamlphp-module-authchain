# SimpleSAMLphp Module AuthChain

This module tries to authenticate a user against multiple AuthSources in a chain.

## Requirements

* PHP >= 8.2
* SimpleSAMLphp >= 2.2

## Installation

Installation can be as easy as executing:

```bash
composer require informaticauco/simplesamlphp-module-authchain
```

## Usage

Edit `config/authsources.php` and add the following _authsource_:

```php
<?php

use SimpleSAML\Module\authchain\Auth\Source\AuthChain;

$config['as1'] = [/*...*/];
$config['as2'] = [/*...*/];

$config['chained'] = [
    AuthChain::class,
    'sources' => ['as1', 'as2'],
];
```

_AuthSources_ defined in the `sources` section must extend `SimpleSAML\Module\core\Auth\UserPassBase` (supporting `login(string $username, string $password): array`) or will be ignored. The first AuthSource that authenticates the user will be used.

## Development & Sandbox

This module uses [simplesamlphp-sandbox](https://github.com/InformaticaUCO/simplesamlphp-sandbox) for local testing and CI end-to-end tests:

```bash
composer install
vendor/bin/phpunit
vendor/bin/phpstan analyse -c phpstan.neon
vendor/bin/phpcs

# Local sandbox with AuthChain chaining example-userpass -> first-source -> second-source
vendor/bin/sandbox up
vendor/bin/sandbox smoke
tests/e2e/sandbox.sh
vendor/bin/sandbox down
```

Demo users available in the sandbox (`http://localhost:8080/simplesaml/`):

* `student` / `studentpass` (matched by `example-userpass`)
* `alice` / `alicepass` (matched by `first-source`)
* `bob` / `bobpass` (matched by `second-source`)
