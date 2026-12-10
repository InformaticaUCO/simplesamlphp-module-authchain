<?php

// Runs after the sandbox's saml20-idp-hosted.php so the sandbox IdP authenticates through AuthChain.
foreach ($metadata as &$entry) {
    $entry['auth'] = 'chained';
}
unset($entry);
