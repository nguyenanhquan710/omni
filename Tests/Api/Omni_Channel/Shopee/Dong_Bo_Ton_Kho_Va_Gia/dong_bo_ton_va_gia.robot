*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../Omni_Channel/Shopee/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia_kw.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_shopee}     100013044
${ma_sp_kv}          SP3534596
######### KOL_8628 ####
${ma_sp_kv}          AUTOinventoryCase1
${id_bang_gia_chung}    0

*** Test Cases ***
[Shopee] Đồng bộ giá bán trên shopee
    [Tags]    KOL-1624  KOL-1553   shopee   smoke   system   live    dev    quick  api    price
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee
    Mapping hàng hóa trên sàn                   ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Đồng bộ tồn kho trên shopee
    [Tags]    KOL-1623  shopee   smoke   system    live   dev   quick   api    inventory
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ tồn                             shopee
    Mapping hàng hóa trên sàn                   ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API

[Shopee] Thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn rồi mở đồng bộ giá bán
    [Tags]    KOL-7708    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      5000
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7707    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn       14234788610

[Shopee] Mở đồng bộ giá bán sau đó thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7706    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      10000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Đồng bộ giá bán trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7705    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_chung}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá của sản phẩm       AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    KOL-7704    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn       14234788610

[Shopee] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    KOL-7703    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Thay đổi bảng giá đồng bộ trên shopee
    [Tags]    KOL-7702    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}    ${identitykey_id}  Get shopee channel id and identitykey id thr API    ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${ma_sp_kv}
    Run keyword and ignore error        Delete product mapping shopee thr API            ${shopee_shop}   ${ma_sp_kv}
    Mapping product with shopee thr API              ${shopee_shop}   ${ma_sku_shopee}  ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   [NUMBERS]
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Kiểm tra đồng bộ giá trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Shopee

Kiểm tra đồng bộ giá trên Shopee
    ${get_map_id}  ${get_item_id}   ${get_parent_item_id}   ${get_item_sku}     Get map id, item id, parent item id in Shopee by item id thr API     ${shopee_shop}    ${ma_sku_shopee}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers   ${response.json()['item']['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Shopee

Kiểm tra đồng bộ tồn kho trên Shopee
    ${get_map_id}  ${get_item_id}   ${get_parent_item_id}   ${get_item_sku}     Get map id, item id, parent item id in Shopee by item id thr API     ${shopee_shop}    ${ma_sku_shopee}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers    ${response.json()['item']['stock']}   ${ton_moi}

Thay đổi giá bán theo VND trong bảng giá qua API
    [Arguments]    ${ten_bang_gia}      ${gia_cong_them}     ${id_bang_gia}=${id_bang_gia_AutoPricebook}
    ${body}     set variable    { "PriceBook": { "IdOld": 0, "CompareName": "${ten_bang_gia}", "CompareIsActive": true, "CompareStartDate": "2022-01-04T15:00:23.1470000+07:00", "CompareEndDate": "2025-01-04T15:00:00.0000000+07:00", "CompareCommodityDisplayType": 1, "TotalPriceBookDetail": 3, "Id": ${id_bang_gia}, "Name": "${ten_bang_gia}", "IsActive": true, "IsGlobal": true, "CreatedDate": "2022-01-04T15:00:28.3370000+07:00", "CreatedBy": 1310980, "ModifiedDate": "2022-07-14T15:20:42.2300000+07:00", "ModifiedBy": 1310980, "RetailerId": ${fb_pos_retailer_id}, "StartDate": "2022-01-04T15:00:23.1470000+07:00", "EndDate": "2025-01-04T15:00:00.0000000+07:00", "ForAllUser": true, "ForAllCusGroup": true, "CommodityDisplayType": 1, "PriceBookBranches": [], "PriceBookDetails": [], "PriceBookCustomerGroups": [], "PriceBookUsers": [], "Invoices": [], "AdrApplications": [], "PriceBookDependency": { "PriceBookId": ${id_bang_gia_AutoPricebook}, "RetailerId": ${fb_pos_retailer_id}, "ParentId": -2, "IsAuto": false, "Value": 5000, "IsPlusSign": true }, "Returns": [], "discountTypes": { "money": "VND", "percent": "%" }, "CalcValueType": "VND", "CalcValue": ${gia_cong_them}, "CalcZone": false, "CalcPriceType": -2, "oparationTypes": { "plus": "+", "sub": "-" }, "oparation": "+", "UseAutoCreateProducts": false, "UseAutoRound": false, "UseAutoRoundValue": 0, "selectedUser": [], "selectedBranch": [], "selectedCustomerGroup": [], "defaultCalcPriceType": -999999, "PriceBookDependencyDto": { "ParentId": -2, "Value": ${gia_cong_them}, "ValueRatio": null, "IsAuto": false, "UseAutoRoundValue": null, "IsPlusSign": true, "UseAutoCreateProducts": null } }, "IsUpdateProduct": true }
    ${headers}     Create Dictionary    branchid=${BRANCH_ID}   retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json
    Create Session    API    ${API_REQUEST_URL}   verify=True
    ${response}=    Post Request    API   /pricebook   data=${body}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Thêm mới hàng hóa vào bảng giá qua API
    [Arguments]    ${id_bang_gia}      ${id_hang_hoa}
    ${body}     set variable    { "ProductId": ${id_hang_hoa}, "PriceBookIds": [ ${id_bang_gia} ] }
    ${headers}     Create Dictionary    branchid=${BRANCH_ID}   retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json
    Create Session    API    ${API_REQUEST_URL}   verify=True
    ${response}=    Post Request    API   /pricebook/addItemsIntoPricebookDetails   data=${body}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xóa hàng hóa khỏi bảng giá qua API
    [Arguments]    ${id_bang_gia}      ${id_hang_hoa}
    ${body}     set variable    { "ProductId": ${id_hang_hoa}, "PriceBookIds": [ ${id_bang_gia} ] }
    ${headers}     Create Dictionary    branchid=${BRANCH_ID}   retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json
    Create Session    API    ${API_REQUEST_URL}   verify=True
    ${response}=    Delete Request    API   /pricebook/pricebookdeleteitems?ProductIds=${id_hang_hoa}&PriceBookIds=${id_bang_gia}   data=${body}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Get thông tin bảng giá qua API
    [Arguments]    ${id_bang_gia}       ${ten_bang_gia}
    ${headers}     Create Dictionary    branchid=${BRANCH_ID}   retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json
    Create Session    API    ${API_REQUEST_URL}   verify=True
    ${response}=    Get Request    API   /pricebook/getlistitems?PriceBookIds=${id_bang_gia}&%24inlinecount=allpages&%24top=10    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${gia_moi}      get value from json    ${response.json()}       $.Data[?(@.Name=='${ten_bang_gia}')].Pb1
    ${gia_moi}      set variable    ${gia_moi}[0]
    set test variable    ${gia_moi}     ${gia_moi}
    [Return]    ${gia_moi}
