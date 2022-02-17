*** Settings ***
Resource          ../api_access.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_danhmuc_hh_co_dvt}    branchs/{0}/products/fp?format=json&Includes=ProductAttributes&ForSummaryRow=true&CategoryId=0&AttributeFilter=[]&ProductKey={1}&ProductTypes=&IsImei=2&IsFormulas=2&IsActive=true&AllowSale=&IsBatchExpireControl=2&ShelvesIds=&TrademarkIds=&StockoutDate=alltime&supplierIds=&take=15&skip=0&page=1&pageSize=15&filter[logic]=and
*** Keywords ***
Get product ID HH Free line
    [Arguments]    ${ma_hh}
    ${endpoint_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_co_dvt}    ${BRANCH_ID}    ${ma_hh}
    ${resp}    Get Request and return body    ${endpoint_hh_co_dvt}
    ${jsonpath_id_sp}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${ma_hh}
    ${get_prd_id}    Get data from response json    ${resp}    ${jsonpath_id_sp}
    run keyword if    '${get_prd_id}'='0'    fail    Hàng hoá có mã hàng '${ma_hh}' không tồn tại
    [Return]     ${get_prd_id}

Tạo hàng hoá thường qua API Free line
    [Arguments]    ${ui_product_code}    ${ten_sp}    ${ten_nhom}    ${gia_ban}    ${giavon}    ${ton}
    ${cat_id}    Get category ID Free line    ${ten_nhom}
    log    ${cat_id}
    ${form_data}    set variable    [{"Id":0,"ProductType":2,"CategoryId":${cat_id},"CategoryName":"","isActive":"false","VariantCount":0,"AllowsSale":"true","isDeleted":"false","Code":" ${ui_product_code}","BasePrice":${gia_ban},"Cost":${gia_von},"LatestPurchasePrice":0,"OnHand":${ton},"OnOrder":0,"OnHandCompareMin":0,"OnHandCompareMax":0,"CompareOnHand":0,"CompareCost":0,"CompareBasePrice":0,"CompareCode":"","CompareBarcode":"","CompareUnit":"","Reserved":0,"ActualReserved":0,"MinQuantity":0,"MaxQuantity":999999999,"CustomId":0,"CustomValue":0,"MasterProductId":0,"Unit":"","ConversionValue":1,"OrderTemplate":"","IsLotSerialControl":"false","IsRewardPoint":"false","FormulaCount":0,"Barcode":"","oldBaseUnit":"","Description":"","GenuineGuarantees":[],"StoreGuarantees":[],"RepeatGuarantee":{"Uuid":-1,"TimeType":2,"ProductId":0,"RetailerId":667336,"Description":"Toàn bộ sản phẩm"},"Name":"${ten_sp}","ListPriceBookDetail":[],"ProductImages":[]}]
    log    ${form_data}
    ${branch_pr_cost}   Set Variable     "Id":${BRANCH_ID},"Name":"autofreeline02"
#    ${branch_pr_cost}     Evaluate    (None, '[{${branch_pr_cost}}]')
    ${data}    Evaluate    (None,'[{${form_data}}]')
#    ${form_data}=    Evaluate    {'ListProducts=': str(${form_data}).replace("'",'"'), 'BranchForProductCosts=': ${branch_pr_cost}}
#    ${form_data}=    Evaluate    {'ListProducts':'${form_data}'}
#    ${form_data}=    Evaluate     {'ListProducts=': str(${form_data}).replace("'",'"')}
#    log    ${form_data}
    ${payload}    Create Dictionary    ListProducts=${data}
    Log    ${payload}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}    verify=True    debug=1
    ${resp1}=    Post Request    lolo    /products/fp    files=${payload}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log to Console    ${resp1.json()}

Get category ID Free line
    [Arguments]    ${category_name}
    # post to get bearer token
    ${header}    Create Dictionary    Authorization=${bearertoken}
    ${params}    Create Dictionary    format=json
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True
    ${resp1}=    RequestsLibrary.Get Request    lolo    /categories    params=${params}    headers=${header}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log   ${resp1.json()}
    ${json_path}    StringFormat.Format String    $..Data[?(@.Name=="{0}")].{1}    ${category_name}    Id
    ${get_raw_data}    Get Value From Json    ${resp1.json()}    ${json_path}
    ${result} =    Evaluate    ${get_raw_data}[0] if ${get_raw_data} else 0
    ${result} =    Evaluate    $result or 0
    Return From Keyword    ${result}