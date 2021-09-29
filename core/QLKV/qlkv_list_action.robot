*** Settings ***
Library           Selenium2Library
Library           StringFormat
Resource          qlkv_list_page.robot

*** Keywords ***
Login QLKV
    [Arguments]    ${input_username}  ${input_password}
    Wait Until Page Contains Element    ${textbox_qlkv_username}      1 min
    Input Text    ${textbox_qlkv_username}    ${input_username}
    Input Text    ${textbox_qlkv_password}    ${input_password}
    Click Element    ${button_qlkv_login}

Go to form add retailer
    Wait Until Page Contains Element    ${menu_qlkv_list_retailer}      1 min
    Click Element    ${menu_qlkv_list_retailer}
    Wait Until Page Contains Element    ${button_add_retailer}        30s
    Click Element    ${button_add_retailer}

Input data in form Detail
    [Arguments]    ${details_name}    ${address}    ${khuvuc}   ${phuongxa}   ${domain_name}    ${phone}    ${website}    ${contract}
    ...   ${maximum_branch}   ${maximum_product}   ${maximum_fanpage}   ${kiot_mail}      ${industry}    ${startdate}    ${enddate}      ${admin_name}   ${admin_username}   ${admin_password}
    Wait Until Page Contains Element    ${textbox_qlkv_details_name}      30s
    Input Text    ${textbox_qlkv_details_name}    ${details_name}
    Input Text    ${textbox_qlkv_address}    ${address}
    Input Text    ${textbox_qlkv_khuvuc}    ${khuvuc}
    Input Text    ${textbox_qlkv_phuongxa}    ${phuongxa}
    Input Text    ${textbox_qlkv_domain}    ${domain_name}
    Run Keyword If    '${phone}' == 'none'    Log     Ignore input      ELSE    Input Text    ${textbox_qlkv_phone}    ${phone}
    Run Keyword If    '${website}' == 'none'    Log     Ignore input      ELSE    Input Text    ${textbox_qlkv_website}    ${website}
    ${contract_type}     StringFormat.Format String    ${contract_type}    ${contract}
    Click Element    ${combobox_contract_type}
    Wait Until Page Contains Element    ${contract_type}      20s
    Click Element    ${contract_type}
    Run Keyword If    '${maximum_branch}' == 'none'    Log     Ignore input      ELSE    Input Text    ${textbox_maximum_branch}    ${maximun_branch}
    Run Keyword If    '${maximum_product}' == 'none'    Log     Ignore input      ELSE    Input Text    ${textbox_maximum_product}    ${maximun_product}
    Run Keyword If    '${maximum_fanpage}' == 'none'    Log     Ignore input      ELSE    Input Text    ${textbox_maximum_fanpage}    ${maximun_fanpage}
    Run Keyword If    '${kiotmail}' == 'none'    Log     Ignore input      ELSE    Input Text    ${textbox_purchase_kiotmail}    ${kiotmail}
    ${industry_type}     StringFormat.Format String    ${item_industry_indropdown}    ${industry}
    Click Element    ${combobox_industry}
    Wait Until Page Contains Element    ${industry_type}      20s
    Click Element    ${industry_type}
    Input Text    ${textbox_startdate}    ${startdate}
    Input Text    ${textbox_enddate}    ${enddate}
    Click Element    ${checkbox_sample_data}

Input data in form Admin user
    [Arguments]    ${admin_name}    ${admin_username}   ${admin_password}
    Input Text    ${textbox_qlkv_admin_name}    ${admin_name}
    Input Text    ${textbox_admin_username}    ${admin_username}
    Input Text    ${textbox_admin_password}    ${admin_password}
