*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot

*** Variables ***
${endpoint_create_customer}                     /fp/customers?Offline=false&Force=false
${endpoint_get_cus_by_phone}                    /fp/customers?Isactive=true&skip=0&top=25&Orderby=-Id&FindString={}&Includes=TotalInvoiced
*** Keywords ***
Get ID Khách hàng theo số điện thoại Kh
    [Arguments]     ${sdt}
    create session    ss1    ${Endpoint_mobile}
    ${endpoint_get_cus_by_phone}    replace string using regexp     ${endpoint_get_cus_by_phone}    {}    ${sdt}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary      Retailer=${Retailer}        Authorization=${bearer}
    ${response}    GET REQUEST    ss1    ${endpoint_get_cus_by_phone}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${cus_id}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Id
    ${cus_id}    set variable    ${cus_id}[0]
    [Return]     ${cus_id}

Get thông tin KH theo số điện thoại
    [Arguments]     ${sdt}
    create session    ss1    ${Endpoint_mobile}
    ${endpoint_get_cus_by_phone}    replace string using regexp     ${endpoint_get_cus_by_phone}    {}    ${sdt}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary      Retailer=${Retailer}        Authorization=${bearer}    verify=True
    ${response}    GET REQUEST    ss1    ${endpoint_get_cus_by_phone}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${cus_id}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Id
    ${cus_id}    set variable    ${cus_id}[0]
    ${cus_code}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Code
    ${cus_code}    set variable    ${cus_code}[0]
    ${cus_name}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Name
    ${cus_name}    set variable    ${cus_name}[0]
    ${cus_inf}    create list      ${cus_id}    ${cus_code}    ${cus_name}
    [Return]     ${cus_inf}

Tạo khách hàng mới
    ${random_number}       generate random string    10    [NUMBERS]
    ${random_name}         generate random string    10
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${format_data}    StringFormat.Format String    'BranchId': '${BranchId}', 'ContactNumber': '${random_number}', 'Id': '-1', 'Name': '${random_name}', 'RetailerId': ' ${RetailerId} '
#    ${format_data}    create dictionary    BranchId = ${BranchId}   ContactNumber = ${random_number}    Id = -1    Name = ${random_name}       RetailerId = ${RetailerId}
    log    ${format_data}
#    ${data}    Evaluate    (none, '[{${format_data}}]')
#    log    ${data}
    ${payload}    Create Dictionary    Key=Cust     Value=${format_data}
#    ${data}     convert string to json    ${data}
#    ${form-data}   evaluate    {'Cust=':${data}}
    ${headers}    Create Dictionary    Content-Type=application/form-data      Retailer=${Retailer}        Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    ${endpoint_create_customer}    files=${payload}     headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

test
    ${cat_id}    Hanghoa.Get category ID    ${ten_nhom}
    log    ${cat_id}
    ${format_data}    StringFormat.Format String    "Id":0,"ProductType":2,"CategoryId":{0},"CategoryName":"","isActive":false,"VariantCount":0,"AllowsSale":true,"isDeleted":false,"Code":"{1}","BasePrice":{2},"Cost":{3},"LatestPurchasePrice":0,"OnHand":{4},"OnHandCompareMin":0,"OnHandCompareMax":0,"CompareOnHand":0,"CompareCost":0,"CompareBasePrice":0,"CompareCode":"","CompareUnit":"","Reserved":0,"MinQuantity":0,"MaxQuantity":999999999,"CustomId":0,"CustomValue":0,"MasterProductId":0,"Unit":"","ConversionValue":1,"OrderTemplate":"","IsLotSerialControl":false,"IsRewardPoint":false,"ProductFormulas":[],"Name":"{5}","ListPriceBookDetail":[],"ProductImages":[]    ${cat_id}    ${ui_product_code}    ${gia_ban}    ${giavon}
    ...    ${ton}    ${ten_sp}
    log    ${format_data}
    ${data}    Evaluate    (None, '[{${format_data}}]')
    ${branch_pr_cost}   Set Variable    "Id":${BRANCH_ID},"Name":"Chi nhánh trung tâm"
    ${branch_pr_cost}     Evaluate    (None, '[{${branch_pr_cost}}]')
    ${payload}    Create Dictionary    ListProducts=${data}     BranchForProductCosts=${branch_pr_cost}
    Log    ${payload}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}    verify=True    debug=1
    ${resp1}=    Post Request    lolo    /products/addmany    files=${payload}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log to Console    ${resp1.json()}