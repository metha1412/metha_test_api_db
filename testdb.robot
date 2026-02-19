*** Settings ***
Library     DatabaseLibrary
Library     Collections
Library     String

*** Variables ***
${product_name}    'Dumbo'
${product_desc}    'elephant'
${product_qty}     100
${product_price}    10.99
${product_rec_status}    'r'
${amount}     1
${db_type}      psycopg2
&{training_platform_db}
...    database=training_platform_db
...    user=doppio-training-user
...    password=Doppio123*
...    host=125.26.15.143
...    port=10004

*** Keywords ***
Connect to database
    DatabaseLibrary.Connect to database
    ...    ${db_type} 
    ...    database=${training_platform_db.database}
    ...    user=${training_platform_db.user}
    ...    password=${training_platform_db.password}
    ...    host=${training_platform_db.host}
    ...    port=${training_platform_db.port}
    BuiltIn.Log to console       Connect to database

Disconnect from database
    DatabaseLibrary.Disconnect from database
    BuiltIn.Log to console       Disconnect to database

Verify if exist in database
    [Arguments]    ${product_name}
    DatabaseLibrary.Check if exists in database             SELECT * FROM product WHERE name=${product_name}
    BuiltIn.Log to console          data existing in database

Get id product using product name from database
    [Arguments]    ${product_name}
    ${result}=    DatabaseLibrary.Query
    ...    SELECT id FROM product WHERE name= ${product_name}
    ${product_id}=    Set Variable    ${result}[0][0]
    BuiltIn.Log to console      ${product_id}
    RETURN      ${product_id}

Get qty product using product id from database
    [Arguments]    ${product_id}
    ${result}=    DatabaseLibrary.Query
    ...    SELECT qty FROM product WHERE id= ${product_id}
    ${product_qty}=    Set Variable    ${result}[0][0]
    BuiltIn.Log to console      remaining ${product_qty}
    RETURN      ${product_qty}

Get product details using product id from database
    [Arguments]    ${product_id}
    ${result}=    DatabaseLibrary.Query
    ...    SELECT id, name, description, qty, price, rec_status FROM product WHERE id= ${product_id}
    BuiltIn.Log to console      ${result}
    RETURN      ${result}

Check product details is constain value
    [Arguments]    ${result}    ${product_id}
    ${row}=    Set Variable    ${result}[0]
    Should Be Equal As Numbers    ${row}[0]    ${product_id}      msg=Product id incorrect
    Should Be Equal As Strings    '${row}[1]'    ${product_name}    msg=Product name incorrect
    Should Be Equal As Strings    '${row}[2]'    ${product_desc}      msg=Product description incorrect
    Should Be Equal As Numbers    ${row}[3]    ${product_qty}       msg=Product qty incorrect
    Should Be Equal As Numbers    ${row}[4]    ${product_price}      msg=Product price incorrect
    Should Be Equal As Strings    '${row}[5]'    ${product_rec_status}      msg=Product rec status incorrect

Update decrease product qty from product id
    [Arguments]    ${product_id}    ${amount}
    ${cur_qty}    Get qty product using product id from database    ${product_id}
    IF    ${cur_qty} > 0
        ${cal_qty}=     BuiltIn.Evaluate     ${cur_qty} - ${amount}
        DatabaseLibrary.Execute Sql String
        ...    UPDATE product SET qty=${cal_qty} WHERE id=${product_id}
        Verify update product qty amount    ${cal_qty}
    END    

Update incress product qty from product id
    [Arguments]    ${product_id}    ${amount}
    ${cur_qty}    Get qty product using product id from database    ${product_id}
    ${cal_qty}=     BuiltIn.Evaluate     ${cur_qty} + ${amount}
    DatabaseLibrary.Execute Sql String
    ...    UPDATE product SET qty=${cal_qty} WHERE id=${product_id}
    Verify update product qty amount    ${cal_qty}
    

Verify update product qty amount
    [Arguments]    ${expected_qty}
    ${product_id}    Get id product using product name from database    ${product_name}
    ${remain_qty}   Get qty product using product id from database    ${product_id}
    BuiltIn.Should Be Equal    ${remain_qty}    ${expected_qty}

Insert new product
    [Arguments]   ${product_name}   ${product_desc}    ${product_qty}    ${product_price}    ${product_rec_status}
    DatabaseLibrary.Execute Sql String
    ...    INSERT INTO product(name, description, qty, price, rec_status) VALUES(${product_name}, ${product_desc}, ${product_qty}, ${product_price}, ${product_rec_status})
    Verify if exist in database     ${product_name}
    BuiltIn.Log to console      product created

Delete product
    [Arguments]    ${product_name}
    ${product_id}    Get id product using product name from database    ${product_name}
    DatabaseLibrary.Execute Sql String
    ...    DELETE FROM product WHERE id=${product_id}
    Verify product has been deleted    ${product_id}

Verify product has been deleted
    [Arguments]    ${product_id}
    ${result}=    Query
    ...    SELECT * FROM product WHERE id=${product_id}
    Should Be Empty    ${result}
    BuiltIn.Log to console      product id ${product_id} deleted

*** Test Cases ***
TC01 - DB Test
    [Tags]      TC001
    Connect to database
    Insert new product    ${product_name}     ${product_desc}    ${product_qty}    ${product_price}    ${product_rec_status}
    ${product_id}    Get id product using product name from database    ${product_name}
    ${product_details}   Get product details using product id from database    ${product_id}
    Check product details is constain value    ${product_details}     ${product_id}
    Delete product    ${product_name}
    Disconnect from database
TC02 - DB Test
    [Tags]      TC002
    Connect to database
    Insert new product    ${product_name}     ${product_desc}    ${product_qty}    ${product_price}    ${product_rec_status}
    ${product_id}    Get id product using product name from database    ${product_name}
    ${product_details}   Get product details using product id from database    ${product_id}
    Check product details is constain value    ${product_details}     ${product_id}
    Update decrease product qty from product id    ${product_id}    ${amount}
    #Update incress product qty from product id    ${product_id}    ${amount}
    Delete product    ${product_name}
