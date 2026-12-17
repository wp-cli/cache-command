Feature: Pluck command available for the transient cache

  Scenario: Nested values from transient can be retrieved at any depth.
    Given a WP install
    And these setup commands:
      | command                                                             |
      | wp eval "set_transient( 'my_key', ['foo' => 'bar'] );"              |
      | wp eval "set_transient( 'my_key_2', ['foo' => ['bar' => 'baz']] );" |

    When I run `wp transient pluck my_key foo`
    Then STDOUT should be:
      """
      bar
      """

    When I run `wp transient pluck my_key_2 foo bar`
    Then STDOUT should be:
      """
      baz
      """

    When I run `wp transient pluck my_key_2 foo bar --format=json`
    Then STDOUT should be:
      """
      "baz"
      """

    When I run `wp transient pluck my_key_2 foo --format=json`
    Then STDOUT should be:
      """
      {"bar":"baz"}
      """

    When I try `wp transient pluck unknown_key foo`
    Then the return code should be 0
    And STDERR should be:
      """
      Warning: Transient with key "unknown_key" is not set.
      """

    When I try `wp transient pluck my_key missing_nested_key`
    Then the return code should be 1
    And STDOUT should be empty

  Scenario: Nested values from site transient can be retrieved at any depth.
    Given a WP multisite install
    And these setup commands:
      | command                                                                  |
      | wp eval "set_site_transient( 'my_key', ['foo' => 'bar'] );"              |
      | wp eval "set_site_transient( 'my_key_2', ['foo' => ['bar' => 'baz']] );" |

    When I run `wp transient pluck my_key foo --network`
    Then STDOUT should be:
      """
      bar
      """

    When I run `wp transient pluck my_key_2 foo bar --network`
    Then STDOUT should be:
      """
      baz
      """

    When I try `wp transient pluck unknown_key foo --network`
    Then the return code should be 0
    And STDERR should be:
      """
      Warning: Transient with key "unknown_key" is not set.
      """

    When I try `wp transient pluck my_key missing_nested_key --network`
    Then the return code should be 1
    And STDOUT should be empty
