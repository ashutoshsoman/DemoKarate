Feature: Objects API

  Background:
    * url baseUrl

  Scenario: List all objects
    Given path 'objects'
    When method get
    Then status 200
    And match response == '#[]'
    And assert response.length > 0
    And match each response contains { id: '#string', name: '#string' }

  Scenario: Get several objects by id
    Given path 'objects'
    And params { id: ['3', '5'] }
    When method get
    Then status 200
    And match response == '#[2]'
    And match response[*].id contains ['3', '5']
    And match response[*].name contains ['Apple iPhone 12 Pro Max', 'Samsung Galaxy Z Fold2']

  Scenario: Get one object by id
    Given path 'objects', '7'
    When method get
    Then status 200
    And match response ==
      """
      {
        "id": "7",
        "name": "Apple MacBook Pro 16",
        "data": {
          "year": 2019,
          "price": 1849.99,
          "CPU model": "Intel Core i9",
          "Hard disk size": "1 TB"
        }
      }
      """

  Scenario: Unknown object id returns not found
    Given path 'objects', '00000000-missing'
    When method get
    Then status 404
    And match response.error contains 'was not found'

  Scenario: A reserved sample object cannot be replaced
    Given path 'objects', '7'
    And request { name: 'Should Not Update', data: { year: 2019 } }
    When method put
    Then status 405
    And match response.error contains 'reserved id'

  Scenario: Create, update, partially update, and delete an object
    * def payload =
      """
      {
        "name": "Karate Test Laptop",
        "data": {
          "year": 2026,
          "price": 10.5,
          "CPU model": "Karate"
        }
      }
      """
    Given path 'objects'
    And request payload
    When method post
    Then status 200
    And match response contains { id: '#string', name: '#(payload.name)', createdAt: '#number', data: '#(payload.data)' }
    * def objectId = response.id

    Given path 'objects', objectId
    When method get
    Then status 200
    And match response contains { id: '#(objectId)', name: '#(payload.name)', data: '#(payload.data)' }

    * def replacement =
      """
      {
        "name": "Karate Test Laptop",
        "data": {
          "year": 2026,
          "price": 20.0,
          "CPU model": "Karate",
          "color": "silver"
        }
      }
      """
    Given path 'objects', objectId
    And request replacement
    When method put
    Then status 200
    And match response contains { id: '#(objectId)', name: '#(replacement.name)', updatedAt: '#number', data: '#(replacement.data)' }

    Given path 'objects', objectId
    And request { name: 'Karate Test Laptop Updated' }
    When method patch
    Then status 200
    And match response contains { id: '#(objectId)', name: 'Karate Test Laptop Updated', updatedAt: '#number' }
    And match response.data == replacement.data

    Given path 'objects', objectId
    When method delete
    Then status 200
    And match response.message contains objectId

    Given path 'objects', objectId
    When method get
    Then status 404
    And match response.error contains 'was not found'
