<?php

// Runs after the sandbox's authsources.php.
// Chains the sandbox's default example-userpass with two additional UserPass sources.
$config['first-source'] = [
    'exampleauth:UserPass',
    'alice:alicepass' => [
        'uid' => ['alice'],
        'eduPersonAffiliation' => ['member', 'student'],
        'authSource' => ['first-source'],
    ],
];

$config['second-source'] = [
    'exampleauth:UserPass',
    'bob:bobpass' => [
        'uid' => ['bob'],
        'eduPersonAffiliation' => ['member', 'staff'],
        'authSource' => ['second-source'],
    ],
];

$config['chained'] = [
    'authchain:AuthChain',
    'sources' => ['example-userpass', 'first-source', 'second-source'],
];
