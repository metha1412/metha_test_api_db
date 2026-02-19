*** Settings ***
Library    RequestsLibrary
Library   String

*** Variables ***
${api_host}     http://localhost:8082
${api_path_login}     /login
${api_path_assets}     /assets
&{api_status_code}    success=200    fail=400    unauthenlize=401
&{api_status}     success=success    error=error   failed=failed
${api_message_tc01}    invalid username or password
${api_message_tc03}    you do not have access to this resource
${api_message_tc05}    id : ***replace*** is already exists , please try with another id
${api_message_tc08}    cannot find this id in database
${username_tc01}    Doppio222
${password_tc01}    1234
${username_tc02}    doppio
${password_tc02}    weBuildBestQa
${username_tc04}    doppio
${password_tc04}    weBuildBestQa
${invalid_token}    Vr278lng6ZVN6gnK2oWIxbwbyd523nam
${asset_id_tc04}     a006
${asset_id_tc05}     a006
${asset_id_tc08}     a099
${asset_name}    Macpro m1
${asset_name_tc06}    Macpro m2
${asset_type}    1
${in_use}     true

*** Keywords ***
Call post login api
    [Arguments]    ${username}    ${password}     ${expec_status_code}
    RequestsLibrary.Create Session     assetSession     ${api_host}
    ${request_body}    BuiltIn.Create Dictionary     username=${username}     password=${password}
    ${resp}=    RequestsLibrary.POST On Session    assetSession    ${api_path_login}     json=${request_body}    expected_status=${expec_status_code} 
    RETURN    ${resp}

Call get all asset api
    [Arguments]    ${token}    ${expec_status_code}
    RequestsLibrary.Create Session     assetSession     ${api_host}
    ${headers}    BuiltIn.Create Dictionary    token=${token}
    ${resp}=    RequestsLibrary.Get On Session    assetSession    ${api_path_assets}      headers=${headers}    expected_status=${expec_status_code}
    RETURN    ${resp}

Call post create asset api
    [Arguments]    ${token}    ${asset_id}    ${asset_name}    ${asset_type}    ${in_use}    ${expec_status_code}
    RequestsLibrary.Create Session     assetSession     ${api_host}
    ${headers}    BuiltIn.Create Dictionary    token=${token}
    ${request_body}    BuiltIn.Create Dictionary     assetId=${asset_id}     assetName=${asset_name}     assetType=${asset_type}     inUse=${in_use}
    ${resp}=    RequestsLibrary.POST On Session    assetSession    ${api_path_assets}     headers=${headers}     json=${request_body}    expected_status=${expec_status_code} 
    BuiltIn.Log to console     ${resp.json()}
    RETURN    ${resp}

Call put modify asset api
    [Arguments]    ${token}    ${asset_id}    ${asset_name}    ${asset_type}    ${in_use}    ${expec_status_code}
    RequestsLibrary.Create Session     assetSession     ${api_host}
    ${headers}    BuiltIn.Create Dictionary    token=${token}
    ${request_body}    BuiltIn.Create Dictionary     assetId=${asset_id}     assetName=${asset_name}     assetType=${asset_type}     inUse=${in_use}
    ${resp}=    RequestsLibrary.PUT On Session    assetSession    ${api_path_assets}     headers=${headers}     json=${request_body}    expected_status=${expec_status_code} 
    BuiltIn.Log to console     ${resp.json()}
    RETURN    ${resp}

Call delete asset api
    [Arguments]    ${token}     ${asset_id}
    RequestsLibrary.Create Session     assetSession     ${api_host}
    ${headers}    BuiltIn.Create Dictionary    token=${token}
    ${api_delete_path}    Set Variable     ${api_path_assets}/${asset_id}
    ${resp}=    RequestsLibrary.DELETE On Session    assetSession    ${api_delete_path}     headers=${headers}
    BuiltIn.Log to console     ${resp.json()}
    RETURN    ${resp}

Check status and message error response
    [Arguments]    ${resp}    ${error_message}
    BuiltIn.Log to console    ${resp}
    BuiltIn.Should be equal    ${resp.json()['status']}     ${api_status.error}
    BuiltIn.Should be equal    ${resp.json()['message']}    ${error_message}

Check status and message failed response
    [Arguments]    ${resp}    ${error_message}
    BuiltIn.Log to console    ${resp}
    BuiltIn.Should be equal    ${resp.json()['status']}     ${api_status.failed}
    BuiltIn.Should be equal    ${resp.json()['message']}    ${error_message}

Check status and message success response
    [Arguments]    ${resp}    
    #${success_message}
    BuiltIn.Log to console    ${resp}
    BuiltIn.Should be equal    ${resp.json()['status']}     ${api_status.success}

Check assets contain at least 1 asset
    [Arguments]    ${resp}
    ${count}=   Get length    ${resp.json()}
    BuiltIn.Log to console    count ${count}
    ${remain_assets}=    Evaluate    ${count}>0
    BuiltIn.Should be true    ${remain_assets}

Get token from success response
    [Arguments]    ${resp}
    BuiltIn.Should be equal    ${resp.json()['status']}     ${api_status.success}
    ${token}=    BuiltIn.Set Variable     ${resp.json()['message']}
    RETURN    ${token}

Check asset constain in asset list
    [Arguments]    ${resp}    ${asset_id}
    ${item_in_list}=    Set Variable    False
    FOR    ${item}    IN    @{resp.json()}
        IF    $item['assetId'] == $asset_id
            ${item_in_list}=    Set Variable    True
            BuiltIn.Log to console     ${item}[assetId]
        END
    END
    Should Be True    ${item_in_list}

Check asset not in asset list
    [Arguments]    ${resp}    ${asset_id}
    ${item_in_list}=    Set Variable    False
    FOR    ${item}    IN    @{resp.json()}
        IF    $item['assetId'] == $asset_id
            ${item_in_list}=    Set Variable    True
            BuiltIn.Log to console     ${item}[assetId]
        END
    END
    Should Not Be True    ${item_in_list}

Check asset duplicated in asset list
    [Arguments]    ${resp}    ${asset_id}
    ${count}=    Set Variable    0
    ${num}=    Set Variable    1
    ${num}=    Convert To Integer    ${num}
    FOR    ${item}    IN    @{resp.json()}
        IF    $item['assetId'] == $asset_id
            ${count}=    Evaluate    ${count}+1     
        END
    END
    BuiltIn.Log to console     ${count}
    Should Be Equal    ${count}     ${num}     msg=asset id is duplicated

Check asset name has been change in asset list
    [Arguments]    ${resp}    ${asset_id}   ${asset_name}
    ${name_change}=    Set Variable    False
    FOR    ${item}    IN    @{resp.json()}
        IF    $item['assetId'] == $asset_id
            IF    $item['assetName'] == $asset_name
                ${name_change}=    Set Variable    True
                BuiltIn.Log to console     ${item}[assetId]
                BuiltIn.Log to console     ${item}[assetName]
            END
        END
    END
    Should Be True    ${name_change}

Replace message response
    [Arguments]     ${message}    ${replace}
    ${message_resp}    String.Replace string    ${message}     
    ...           ***replace***     ${replace}
    RETURN     ${message_resp}

*** Test Cases ***
TC001 Verify Call api with invalid username and password
    [Documentation]   1.Call API with wrong password 2.Verify status code is 401 3.Verify status message is error 4.Verify error message is invalid username or password
    [Tags]      TC001

    ${resp}    Call post login api    ${username_tc01}     ${password_tc01}    ${api_status_code.unauthenlize}
    Check status and message error response     ${resp}    ${api_message_tc01}

TC002 Verify that can get asset list from get api correctly
    [Documentation]    1.Call API with valid password to get token 2.Call API to get assets 3.Verify status code is 200 4.Verify response contain at least 1 asset
    [Tags]      TC002
    ${resp}    Call post login api    ${username_tc02}     ${password_tc02}    ${api_status_code.success}
    ${login_token}   Get token from success response    ${resp}
    BuiltIn.Log to console    ${login_token}
    ${resp_assets}    Call get all asset api    ${login_token}    ${api_status_code.success}
    BuiltIn.Log to console    ${resp_assets.json()}
    Check assets contain at least 1 asset    ${resp_assets}

TC003 Verify that get asset API always require valid token
    [Documentation]     1.call asset API with invalid token or with no token  2.check response code = 401 3.check error message
    [Tags]      TC003 
    ${resp_assets1}    Call get all asset api    ${EMPTY}    ${api_status_code.unauthenlize}
    Check status and message error response     ${resp_assets1}    ${api_message_tc03}
    ${resp_assets2}    Call get all asset api    ${invalid_token}    ${api_status_code.unauthenlize}
    Check status and message error response     ${resp_assets2}    ${api_message_tc03}

TC004 Verify that create asset API can work correctly
    [Documentation]    1.call create asset API (POST /assets) with valid token 2.check response code = 200 3.check status message = success 4.check that created asset can be returned from GET /assets
    [Tags]      TC004
    ${resp}    Call post login api    ${username_tc04}     ${password_tc04}    ${api_status_code.success}
    ${login_token}   Get token from success response    ${resp}
    BuiltIn.Log to console    ${login_token}
    ${resp}   Call post create asset api      ${login_token}    ${asset_id_tc04}    ${asset_name}    ${asset_type}    ${in_use}    ${api_status_code.success}
    #Check status and message success response     ${resp}
    ${resp_assets}    Call get all asset api    ${login_token}    ${api_status_code.success}
    Check asset constain in asset list     ${resp_assets}     ${asset_id_tc04} 


TC005 Verify that cannot create asset with duplicated ID 
    [Documentation]    1.call create asset with valid token but use duplicate asset ID  2.check status message  3.check error message   4.check that no duplicated asset returned from GET /assets
    [Tags]      TC005
    ${resp}    Call post login api    ${username_tc04}     ${password_tc04}    ${api_status_code.success}
    ${login_token}   Get token from success response    ${resp}
    BuiltIn.Log to console    ${login_token}
    ${resp}   Call post create asset api      ${login_token}    ${asset_id_tc05}    ${asset_name}    ${asset_type}    ${in_use}    ${api_status_code.success}
    ${message}   Replace message response     ${api_message_tc05}     ${asset_id_tc05}
    Check status and message failed response     ${resp}     ${message}
    ${resp_assets}    Call get all asset api    ${login_token}    ${api_status_code.success}
    Check asset duplicated in asset list     ${resp_assets}     ${asset_id_tc05}

TC006 Verify that modify asset API can work correctly 
    [Documentation]     1.call modify asset with valid token and try to change name of some asset   2.check status message = success    3.call get api to check that asset Name has been changed 
    [Tags]      TC006
    ${resp}    Call post login api    ${username_tc04}     ${password_tc04}    ${api_status_code.success}
    ${login_token}   Get token from success response    ${resp}
    BuiltIn.Log to console     ${login_token}
    ${resp}   Call put modify asset api      ${login_token}    ${asset_id_tc05}    ${asset_name_tc06}    ${asset_type}    ${in_use}    ${api_status_code.success}
    Check status and message success response     ${resp}
    ${resp_assets}    Call get all asset api    ${login_token}    ${api_status_code.success}
    Check asset name has been change in asset list    ${resp_assets}    ${asset_id_tc05}    ${asset_name_tc06}

TC007 Verify that delete asset API can work correctly
    [Documentation]    1.call delete asset    2.call GET to check that asset has been deleted 
    [Tags]      TC007
    ${resp}    Call post login api    ${username_tc04}     ${password_tc04}    ${api_status_code.success}
    ${login_token}   Get token from success response    ${resp}
    BuiltIn.Log to console     ${login_token}
    ${asset_resp}    Call delete asset api    ${login_token}     ${asset_id_tc05}
    ${asset_resp2}    Call get all asset api    ${login_token}    ${api_status_code.success}
    Check asset not in asset list    ${asset_resp2}    ${asset_id_tc05}
TC008 Verify that cannot delete asset which ID does not exists
    [Documentation]    1.call delete asset with non-existing id     2.check error message 
    [Tags]      TC008
    ${resp}    Call post login api    ${username_tc04}     ${password_tc04}    ${api_status_code.success}
    ${login_token}   Get token from success response    ${resp}
    BuiltIn.Log to console     ${login_token}
    ${asset_resp}    Call delete asset api    ${login_token}     ${asset_id_tc08}
    Check status and message failed response     ${asset_resp}     ${api_message_tc08}