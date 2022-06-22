*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
${endpoint_create_product}                    /fp/products
#${Retailer}                                   xteamautotest
*** Keywords ***
Tạo hàng hóa
    [Arguments]     ${Retailer}    ${UserName}    ${pass_word}
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    2    [NUMBERS]
    ${ten_hang_hoa}   catenate    AUTO_NAME_${rand_str}
    ${body}     set variable    { "Product": { "AllowsSale": true, "BasePrice": ${rand_num}, "CategoryId": 1001960556, "Code": "", "Cost": 0, "Description": "", "HasVariants": false, "Id": 0, "IsActive": true, "IsDeleted": false, "IsFavorite": false, "IsRewardPoint": false, "MasterProductId": 0, "Name": "${ten_hang_hoa}", "OnHand": 0, "OrderTemplate": "", "ProductAttributes": [], "ProductGroup": 0, "ProductType": 0, "ProductUnits": [], "Reserved": 0, "Weight": 0 } }
    ${bearer_token}   Get Bearer token from app
    ${headers}   create dictionary
    ...     Authorization=Bearer ${bearer_token}
    ...     Content-Type=application/json
    ...     Retailer=${Retailer}
    create session    session1      ${endpoint_mobile}      headers=${headers}      verify=True
    ${response}       post request      session1    ${endpoint_create_product}      data=${body}
    log    ${response.json()}
    should be equal as strings    ${response.status_code}       200
    Log    ${response.json()}
    log to console     Tạo hàng hóa '${ten_hang_hoa}' có ID:    thành công

Get thông tin hàng hóa
    [Arguments]    ${Retailer}      ${id_hang_hoa}
