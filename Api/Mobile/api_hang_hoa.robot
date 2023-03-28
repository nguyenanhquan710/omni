*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           Collections
Library           BuiltIn
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
Resource          ../api_access.robot
*** Variables ***
${endpoint_addproductmapping}                 /fp/omnichannel/addproductmapping
${endpoint_mappingproducts}                   /fp/omnichannel/mappingproducts
${endpoint_danhmuc_hh_search_product_key}     /branchs/{0}/masterproducts?format=json&Includes=ProductAttributes&IsTabVariants=true&%24inlinecount=allpages&ProductKey={1}

*** Keywords ***
Xóa maping hàng hóa 1-1 bằng sản phẩm KV
    [Arguments]     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${mapping_id_check}    run keyword and return status     set variable      ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}
    ${mapping_id}      set variable if    '${mapping_id_check}'=='True'    ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}    0
    run keyword if     '${mapping_id}'=='0'    fail     hàng hóa ${ma_hh_kv} không có mapping hàng hóa
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    #Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request    session1    /fp/omnichannel/deleteProductMappingById?ProductMappingId=${mapping_id}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     "status":"OK"
    [Return]     ${response}

Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn
    [Arguments]    ${ma_hh_kv}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    ${body}    set variable     {"productIds":[${pr_kv_id}]}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mappingproducts    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Get thông tin hàng hóa bán chạy nhất theo số thứ tự
    [Arguments]     ${stt_cua_hh}
    [Documentation]     ${stt_cua_hh} Là số thue tự HH mà b muốn lấy thông tin, key word sẽ trả về kết quả theo thứ tự: id hh, id nhóm hh, tên hh, mã hh, giá bán
    ${i}    set variable     ${stt_cua_hh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/products/sync?BranchId=${BranchId}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json    ${response.json()}    $.Data..Id
    log    ${id_hh}    #ID HÀNG HÓA
    ${CategoryId}    get value from json    ${response.json()}    $.Data..CategoryId
    log    ${CategoryId}    # id nhóm hàng hóa
    ${FullName}    get value from json    ${response.json()}    $.Data..FullName
    log    ${FullName}    # tên hh
    ${Code}    get value from json    ${response.json()}    $.Data..Code
    log    ${Code}    # mã hh
    ${gia_ban}    get value from json    ${response.json()}    $.Data..BasePrice
    log    ${gia_ban}    # giá bán
    @{list_inf_hh}    create list    ${id_hh}[${i}]    ${CategoryId}[${i}]    ${FullName}[${i}]    ${Code}[${i}]    ${gia_ban}[${i}]
    [Return]    ${list_inf_hh}

Get ID nhóm hàng theo tên
    [Arguments]     ${ten_nhom_hang}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/categories
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_nhom_hang}    get value from json    ${response.json()}    $.Data[?(@.Name=='${ten_nhom_hang}')].Id
    ${id_nhom_hang}    set variable if    ${id_nhom_hang}    ${id_nhom_hang}[0]    0
    [Return]    ${id_nhom_hang}

Get ID nhóm hàng con theo tên và ID nhóm hàng cha
    [Arguments]     ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}
    ${id_nhom_hang_cha}    Get ID nhóm hàng theo tên      ${ten_nhom_hang_cha}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/categories
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_nhom_hang_con}    get value from json    ${response.json()}    $.Data[?(@.Name=='${ten_nhom_hang_con}'& @.ParentId==${id_nhom_hang_cha})].Id
    ${id_nhom_hang_con}    set variable if    ${id_nhom_hang_con}    ${id_nhom_hang_con}[0]    0
    [Return]    ${id_nhom_hang_con}

Tạo hàng hóa trên app
    [Documentation]    nếu nhóm hàng chưa được tạo thì api NÀY sẽ FAIL
    [Arguments]    ${ten_hh}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=60000    ${gia_ban}=85000    ${ton_kho}=120
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ma_hh_1}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${ma_hh}    set variable if     '${ma_hh}'!='auto'    ${ma_hh}    ${ma_hh_1}
    ${CategoryId}    Get ID nhóm hàng theo tên     ${nhom_hang}
    ${body}     set variable   {"Product": {"AllowsSale":true,"BasePrice":${gia_ban},"CategoryId":${CategoryId},"Code":"${ma_hh}","Cost":${gia_von}.0,"Description":"","HasVariants":false,"Id":0,"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsMedicineProduct":false,"IsRewardPoint":true,"IsTimeType":false,"IsTopping":false,"MaxQuantity":9.99999999E8,"MinQuantity":0.0,"Name":"${ten_hh}","OnHand":${ton_kho}.0,"ProductAttributes":[],"ProductType":2,"RewardPoint":0,"TradeMarkName":"","Weight":0.0}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $.Id
    ${ma_hh}    get value from json      ${response.json()}    $.Code
    ${id_hh}    set variable      ${id_hh}[0]
    ${ma_hh}    set variable      ${ma_hh}[0]
    ${id_hh}    set variable      ${id_hh}
    ${ma_hh}    set variable      ${ma_hh}
    log to console     Tạo hàng hóa "${ten_hh}" có id "${id_hh}" thành công
    [Return]    ${id_hh}    ${ma_hh}    ${gia_ban}

Tạo hàng hóa đơn vị tính + phân loại trên app
    [Arguments]    ${ten_hh}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=1000    ${gia_ban}=10000    ${ton_kho}=1000
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ma_hh}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${CategoryId}    Get ID nhóm hàng theo tên     ${nhom_hang}
    ${gia_ban}    convert to number    ${gia_ban}
    ${base_price_prd_unit}      evaluate    ${gia_ban}*10
    ${body}     set variable    { "Product": { "AllowsSale": true, "BasePrice": ${gia_ban}, "CategoryId": ${CategoryId}, "Code": "", "ConversionValue": 1, "Cost": ${gia_von}, "Description": "", "HasVariants": true, "Id": 0, "IsActive": true, "IsDeleted": false, "IsFavorite": false, "IsRewardPoint": false, "MasterProductId": 0, "MasterUnitId": 0, "Name": "${ten_hh}", "OnHand": ${ton_kho}, "OrderTemplate": "", "ProductAttributes": [ { "AttributeId": 1001111389, "Name": "MÀU", "ProductId": 0, "Value": "đỏ" } ], "ProductGroup": 0, "ProductType": 0, "Reserved": 0, "Unit": "gói", "Weight": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True       max_retries=${max_retries}
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $.Id
    ${ma_hh}    get value from json      ${response.json()}    $.Code
    ${id_hh}    set variable      ${id_hh}[0]
    ${ma_hh}    set variable      ${ma_hh}[0]
    ${id_hh}    set variable      ${id_hh}
    ${ma_hh}    set variable      ${ma_hh}
    log to console     Tạo hàng hóa "${ten_hh}" có id "${id_hh}" thành công
    [Return]    ${id_hh}

Tạo hàng hóa có nhiều đơn vị tính trên app
    [Arguments]    ${ten_hh}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=1000    ${gia_ban}=10000    ${ton_kho}=1000
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ma_hh}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${CategoryId}    Get ID nhóm hàng theo tên     ${nhom_hang}
    ${gia_ban}    convert to number    ${gia_ban}
    ${base_price_prd_unit1}      evaluate    ${gia_ban}*5
    ${base_price_prd_unit2}      evaluate    ${gia_ban}*10
    ${body}     set variable    {"Product": { "Reserved": 0, "Code": "", "IsFavorite": false, "MasterProductId": 0, "ProductType": 0, "OnHand": ${ton_kho}, "ProductAttributes": [], "HasVariants": false, "ConversionValue": 1, "OrderTemplate": "", "Name": "${ten_hh}", "ProductGroup": 0, "ProductUnits": [ { "Unit": "hộp", "BasePrice": ${base_price_prd_unit1}, "Code": "", "ConversionValue": 5 }, { "Unit": "thùng", "BasePrice": ${base_price_prd_unit2}, "Code": "", "ConversionValue": 10 } ], "MasterUnitId": 0, "Id": 0, "Description": "", "CategoryId": ${CategoryId}, "Unit": "cái", "IsActive": true, "AllowsSale": true, "BasePrice": ${gia_ban}, "IsDeleted": false, "IsRewardPoint": false, "Weight": 0, "Cost": ${gia_von}}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True       max_retries=${max_retries}
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $.Id
    ${ma_hh}    get value from json      ${response.json()}    $.Code
    ${id_hh}    set variable      ${id_hh}[0]
    ${ma_hh}    set variable      ${ma_hh}[0]
    ${id_hh}    set variable      ${id_hh}
    ${ma_hh}    set variable      ${ma_hh}
    log to console     Tạo hàng hóa "${ten_hh}" có id "${id_hh}" thành công
    [Return]    ${id_hh}

Tạo hàng hóa với nhóm hàng con trên app
    [Arguments]    ${ten_hh}    ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}    ${ma_hh}=auto    ${gia_von}=60000    ${gia_ban}=85000    ${ton_kho}=120
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ma_hh}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${CategoryId}    Get ID nhóm hàng con theo tên và ID nhóm hàng cha     ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}
    ${body}     set variable   {"Product": {"AllowsSale":true,"BasePrice":${gia_ban},"CategoryId":${CategoryId},"Code":"${ma_hh}","Cost":${gia_von}.0,"Description":"","HasVariants":false,"Id":0,"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsMedicineProduct":false,"IsRewardPoint":true,"IsTimeType":false,"IsTopping":false,"MaxQuantity":9.99999999E8,"MinQuantity":0.0,"Name":"${ten_hh}","OnHand":${ton_kho}.0,"ProductAttributes":[],"ProductType":2,"RewardPoint":0,"TradeMarkName":"","Weight":0.0}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $.Id
    ${ma_hh}    get value from json      ${response.json()}    $.Code
    ${id_hh}    set variable      ${id_hh}[0]
    ${ma_hh}    set variable      ${ma_hh}[0]
    ${id_hh}    set variable      ${id_hh}
    ${ma_hh}    set variable      ${ma_hh}
    log to console     Tạo hàng hóa "${ten_hh}" có id "${id_hh}" thành công
    [Return]    ${id_hh}

Tạo hàng hóa có nhiều phân loại hàng trên app
    [Arguments]    ${ten_hh}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=2000    ${gia_ban}=20000    ${ton_kho}=500
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ma_hh}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${CategoryId}    Get ID nhóm hàng theo tên     ${nhom_hang}
    ${body}     set variable   { "Products":[ { "IsRewardPoint":true, "FullName":"đỏ - S", "IsLotSerialControl":false, "MinQuantity":0, "HasVariants":false, "OnHand":${ton_kho}, "ConversionValue":1, "Cost":${gia_von}, "ProductAttributes":[ { "ProductId":0, "Name":"MÀU", "AttributeId":1001111389, "Value":"đỏ" }, { "ProductId":0, "Name":"SIZE", "AttributeId":1001111390, "Value":"S" } ], "Name":"${ten_hh}", "Id":0, "Code":"", "Description":"", "isBaseProduct":true, "BasePrice":${gia_ban}, "MasterCode":"đỏ-S", "ProductType":2, "CategoryId":${CategoryId}, "VariantCount":0, "AllowsSale":true, "Weight":0, "CategoryName":"", "MaxQuantity":999999999 }, { "MaxQuantity":999999999, "Weight":0, "Name":"${ten_hh}", "IsLotSerialControl":false, "Cost":${gia_von}, "Code":"", "MinQuantity":0, "isBaseProduct":true, "VariantCount":0, "CategoryId":${CategoryId}, "OnHand":${ton_kho}, "HasVariants":false, "BasePrice":${gia_ban}, "FullName":"đỏ - M", "Id":0, "AllowsSale":true, "ConversionValue":1, "MasterCode":"đỏ-M", "CategoryName":"", "IsRewardPoint":true, "Description":"", "ProductType":2, "ProductAttributes":[ { "ProductId":0, "Name":"MÀU", "AttributeId":1001111389, "Value":"đỏ" }, { "ProductId":0, "Name":"SIZE", "AttributeId":1001111390, "Value":"M" } ] }, { "Code":"", "isBaseProduct":true, "ProductType":2, "BasePrice":${gia_ban}, "CategoryName":"", "HasVariants":false, "Name":"${ten_hh}", "ProductAttributes":[ { "ProductId":0, "Name":"MÀU", "AttributeId":1001111389, "Value":"xanh" }, { "ProductId":0, "Name":"SIZE", "AttributeId":1001111390, "Value":"S" } ], "VariantCount":0, "IsRewardPoint":true, "ConversionValue":1, "MasterCode":"xanh-S", "MinQuantity":0, "CategoryId":${CategoryId}, "Cost":${gia_von}, "FullName":"xanh - S", "MaxQuantity":999999999, "Description":"", "Id":0, "OnHand":${ton_kho}, "AllowsSale":true, "Weight":0, "IsLotSerialControl":false }, { "FullName":"xanh - M", "Code":"", "OnHand":${ton_kho}, "AllowsSale":true, "Id":0, "HasVariants":false, "CategoryId":${CategoryId}, "CategoryName":"", "Cost":${gia_von}, "VariantCount":0, "MasterCode":"xanh-M", "Name":"${ten_hh}", "ProductType":2, "BasePrice":${gia_ban}, "ProductAttributes":[ { "ProductId":0, "Name":"MÀU", "AttributeId":1001111389, "Value":"xanh" }, { "ProductId":0, "Name":"SIZE", "AttributeId":1001111390, "Value":"M" } ], "ConversionValue":1, "MinQuantity":0, "isBaseProduct":true, "MaxQuantity":999999999, "IsRewardPoint":true, "IsLotSerialControl":false, "Weight":0, "Description":"" } ], "SessionUpload":"FC3DE5EC-8437-4B1E-82E2-159B32A4ED24" }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True       max_retries=${max_retries}
    ${response}    post request    session1     /fp/products/addmany   data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $..Id
    ${id_hh}    set variable      ${id_hh}
    log to console     Tạo hàng hóa "${ten_hh} thành công
    [Return]    ${id_hh}

Xóa hàng hóa trên app
    [Documentation]    TRÊN APP chưa có api get id hàng hóa, nên key này chỉ dùng đc sau khi tạo hh
    [Arguments]    ${id_hh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    DELETE REQUEST    session1    /fp/products/${id_hh}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    should contain     ${response}     Xóa dữ liệu thành công
    log to console     Xóa dữ liệu thành công


Chọn hàng hóa trên sàn TMDT để liên kết hàng hóa KV
    [Documentation]    phải kết nối sàn TMĐT trước, nếu ko api này sẽ fail (TK shopee 0374656378  KiotViet@2021 ) - addproductmapping
    [Arguments]    ${ten_hh}      ${id_hh}    ${ma_hh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate    {"ProductMapping": {"ChannelId": 399649, "ParentProductChannelId": "14234788610", "ProductChannelId": "14234788610", "ProductChannelName": "AUTOPriceSync1", "ProductChannelSku": "", "ProductChannelType": 2, "ProductKvFullName": "auto create hh ${ten_hh}", "ProductKvId": ${id_hh}, "ProductKvSku": "${ma_hh}", "RetailerCode": "${retailer}", "RetailerId": ${RetailerId}}}
    log     ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json   accept=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    POST REQUEST    session1    ${endpoint_addproductmapping}        data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Liên kết hàng hóa
    [Documentation]    phải kết nối sàn TMĐT trước, nếu ko api này sẽ fail (TK shopee 0374656378  KiotViet@2021 ) - mappingproducts
    [Arguments]       ${id_hh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate    {"productIds":[${id_hh}]}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    POST REQUEST    session1    ${endpoint_mappingproducts}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Chỉnh sửa lại HH đã tạo
    [Arguments]    ${id_hh}    ${ten_hh}    ${ma_hh}    ${gia_ban}=0    ${gia_von}=0    ${ton_kho}=0    ${Description}= Đây là mô tả HH khi chỉnh sửa    ${nhom_hh}=auto_test
    [Documentation]     Chú ý nhóm hàng hóa nếu chưa có thì sẽ fail, nếu không điền thông tin thay đổi => thì thông tin sẽ bị đổi thành 0 (Trừ nhóm hàng)
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
#    ${ma_hh}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${CategoryId}    Get ID nhóm hàng theo tên     ${nhom_hh}
    ${body}    set variable    {"Product":{"AllowsSale":true,"BasePrice":${gia_ban},"CategoryId":${CategoryId},"Code":"${ma_hh}","Cost":${gia_von}.0,"Description":"${Description}","HasVariants":false,"Id":${id_hh},"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsMedicineProduct":false,"IsRewardPoint":true,"IsTimeType":false,"IsTopping":false,"MaxQuantity":9.99999999E8,"MinQuantity":0.0,"Name":"${ten_hh}","OnHand":${ton_kho}.0,"ProductAttributes":[],"ProductType":2,"RewardPoint":0,"TradeMarkName":"","Weight":0.0}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    log to console     Hàng hóa "${ten_hh}" có id "${id_hh}" chỉnh sửa thành công
    [Return]    ${response.text}

Tạo nhóm hàng
    [Arguments]    ${ten_nhom_hang}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate    {"Category": {"Name": "${ten_nhom_hang}"}}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/categories    data=${body}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo nhóm hàng có nhiều cấp
    [Arguments]         ${id_nhom_hang_cha}     ${ten_nhom_hang_con}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate    {"Category": {"Name": "${ten_nhom_hang_con}","ParentId": "${id_nhom_hang_cha}"}}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/categories    data=${body}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Get ID hàng hóa theo tên hàng hóa
    [Arguments]    ${input_product}
    ${bearertoken}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    set test variable    ${bearertoken}     ${bearertoken}
    ${list_id_sp}    Create List
    ${endpoint_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_search_product_key}    ${BranchId}     ${input_product}
    ${resp}    Get Request and return body    ${endpoint_hh_co_dvt}     ${Endpoint_kiotonline_web_api}
    ${jsonpath_id_sp}    StringFormat.Format String     $.Data..ProductId
    ${id_hang_hoa}    Get data from response json    ${resp}    ${jsonpath_id_sp}
    set test variable    ${id_hang_hoa}     ${id_hang_hoa}
    Return From Keyword    ${id_hang_hoa}

Get thông tin hàng hóa trên app
    [Arguments]    ${id_hang_hoa}    ${detail}=no
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    GET REQUEST    session1    /fp/products/${id_hang_hoa}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${product_code}     get value from json      ${response.json()}     $..Code
    set test variable    ${product_code}        ${product_code}[0]
    ${gia_ban}      get value from json     ${response.json()}  $..BasePrice
    set test variable    ${gia_ban}        ${gia_ban}[0]
    ${pr_inf}    set variable if     '${detail}'=='no'    ${product_code}    ${response}
    [Return]     ${pr_inf}

Lấy thông tin tồn kho hh KV
    [Arguments]     ${input_product}
    ${bearertoken}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    set test variable    ${bearertoken}     ${bearertoken}
    ${list_id_sp}    Create List
    ${endpoint_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_search_product_key}    ${BranchId}     ${input_product}
    ${resp}    Get Request and return body    ${endpoint_hh_co_dvt}     ${Endpoint_kiotonline_web_api}
    ${ton_kho}    set variable     ${resp['Data'][0]['OnHand']}
    [Return]     ${ton_kho}

Lấy danh sách hàng hóa KV
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    Get request   session1    /fp/products/sync?BranchId=3040&IncludeRemoved=false
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Get ID hàng hóa KV theo mã hàng hóa
    [Arguments]     ${ma_hh_kv}
    ${resp}         Lấy danh sách hàng hóa KV
    ${id_hh}        get value from json             ${resp.json()}      $..Data[?(@.Code=='${ma_hh_kv}')].Id
    ${id_hh}        set variable if                 ${id_hh}            ${id_hh}[0]     0
    [Return]     ${id_hh}