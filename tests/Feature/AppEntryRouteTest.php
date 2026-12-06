<?php

namespace Tests\Feature;

use Tests\TestCase;

class AppEntryRouteTest extends TestCase
{
    public function test_the_home_address_opens_the_management_app(): void
    {
        $this->get('/')->assertRedirect('/app/');
    }

    public function test_app_entry_redirects_to_the_app_folder(): void
    {
        $this->get('/app')->assertRedirect('/app/');
    }
}
