<?php
require_once __DIR__ . '/config/auth.php';

if (isLoggedIn()) {
    redirectTo(defaultHomePath());
}

redirectTo('pages/login.php');
