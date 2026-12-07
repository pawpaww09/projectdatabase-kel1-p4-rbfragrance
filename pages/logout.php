<?php
require_once __DIR__ . '/../config/auth.php';

logoutUser();
startAppSession();
setFlash('info', 'Anda telah keluar dari sistem RbFragrance.');
redirectTo('pages/login.php');
