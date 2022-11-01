*** Settings ***
Resource          api_access.robot
Library           StringFormat
Library           DateTime
Resource          ../Common/Lib/computation.robot

*** Variables ***
${endpoint_phieu_sx}     /manufacturing?kvuniqueparam=2020
${endpoint_ds_phieu_sx}     /manufacturing?format=json&Includes=Product&Includes=User&%24inlinecount=allpages
${endpoint_delete_phiue_sx}     /manufacturing/{0}?CompareCode={1}&CompareStatus=1

*** Keywords ***
Get manufacturing id thr API
    [Arguments]      ${input_ma_phieu}
    ${jsonpath_maphieu_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${input_ma_phieu}
    ${resp}  Get Request and return body       ${endpoint_ds_phieu_sx}
    ${get_id_phieu}    Get data from response json    ${resp}    ${jsonpath_maphieu_id}
    Return From Keyword    ${get_id_phieu}

Delete manufacturing thr API
    [Timeout]   2 mins
    [Arguments]    ${input_ma_phieu}
    ${get_id_phieu}   Get manufacturing id thr API    ${input_ma_phieu}
    ${endpoint_delete_psx}    StringFormat.Format String    ${endpoint_delete_phiue_sx}    ${get_id_phieu}    ${input_ma_phieu}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/x-www-form-urlencoded
    ${resp}=    Delete Request    lolo    ${endpoint_delete_psx}    headers=${headers}    allow_redirects=True
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Add manufacturing thr API
    [Arguments]         ${input_ma_sp}      ${input_so_luong}
    ${ma_phieu}      Generate code automatically    SX
    ${get_pr_id}    Get Product ID      ${input_ma_sp}
    ${payload}    StringFormat.Format String    {{"Manufacturing":{{"Id":0,"Code":"{0}","Description":"","Quantity":{1},"Product":{{"__type":"<>f__AnonymousType205`14[[System.Int64, mscorlib],[System.String, mscorlib],[System.String, mscorlib],[System.Decimal, mscorlib],[System.Double, mscorlib],[System.Decimal, mscorlib],[System.Decimal, mscorlib],[System.Nullable`1[[System.Int64, mscorlib]], mscorlib],[System.Double, mscorlib],[System.Boolean, mscorlib],[System.Nullable`1[[System.Byte, mscorlib]], mscorlib],[System.Nullable`1[[System.Int32, mscorlib]], mscorlib],[System.Nullable`1[[System.Boolean, mscorlib]], mscorlib],[System.Nullable`1[[System.Int32, mscorlib]], mscorlib]], KiotViet.Web.Api","Id":{2},"Name":"abc","Code":"SPSX01","BasePrice":50000,"OnHand":100,"Cost":416684.22,"LatestPurchasePrice":0,"Reserved":0,"IsLotSerialControl":false,"ProductType":2,"ProductFormulaHistoryId":"","IsBatchExpireControl":false,"IsWarranty":0}},"Status":1,"ProductId":{2},"ProductCode":"SPSX01","ProductFormulaHistoryId":""}}}}    ${ma_phieu}   ${input_so_luong}     ${get_pr_id}
    log    ${payload}
    ${headers1}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;charset=utf-8      accept=application/json, text/plain, */*
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo    ${endpoint_phieu_sx}    data=${payload}    headers=${headers1}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Return From Keyword    ${ma_phieu}
