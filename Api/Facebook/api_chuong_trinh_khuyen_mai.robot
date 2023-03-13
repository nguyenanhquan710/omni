*** Settings ***
Library           DateTime
Library           StringFormat
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../api_access.robot
Resource          ../api_hanghoa.robot
Resource          ../api_nhanvien.robot
Resource          ../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
*** Variables ***
*** Keywords ***
Lấy thông tin chương trình khuyến mại
    [Arguments]    ${key}    # ${key} là mã chương trình KM hoặc tên chương trình KM
    ${headers}     Create Dictionary    Authorization=${bearertoken}    accept=application/json, text/plain, /     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns?Includes=SalePromotions&%24inlinecount=allpages&%24top=15&%24filter=(IsActive+eq+1+and+(substringof(%27${key}%27%2CCode)+or+substringof(%27${key}%27%2CName)))
    ## delete request
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     get request    API    ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng
    [Documentation]     ${is_fixed_quantity} = option "Hàng tặng không nhân theo số lượng mua", giá trị = true thì mua 10 vẫn tặng 1, giá trị = false thì mua 10 tặng 10
    [Arguments]     ${campaign_name}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     run keyword if     '${campaign_code}'=='random'    catenate    KM${random}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    set variable    { "Campaign": { "Id": 0, "Name": "${campaign_name}", "IsActive": true, "ApplyMonths": "", "ApplyDates": "", "Weekday": "", "Hour": "", "IsGlobal": true, "ForAllUser": true, "ForAllCusGroup": true, "Type": 1, "PromotionType": 6, "SalePromotions": [ { "Uuid": "${uu_id}", "Type": 1, "PromotionType": 6, "InvoiceValue": 0, "PrereqProductId": null, "PrereqCategoryId": 0, "PrereqCategoryIds": "0", "PrereqQuantity": 1, "Discount": null, "DiscountRatio": null, "DiscountType": "%", "ReceivedProductId": null, "ReceivedCategoryId": 0, "ReceivedQuantity": 1, "ProductDiscount": null, "ProductDiscountRatio": null, "ProductDiscountType": "%", "ReceivedVoucherCampaignIds": null, "RetailerId": ${retailer_id}, "PrereqHirenchyCategoryStr": "sản phẩm bất kỳ trong mọi nhóm hàng", "PrereqProductIds": null, "PrereqEntity": { "Type": 4, "conditionUuid": "${uu_id}", "CategoryIds": "0", "HasVariants": false, "ProductIds": "", "MasterProductIds": [], "ProductCodes": "", "SubCategoryIds": [], "hasVariantsMasterProductIds": [], "Id": 0, "Name": "Tất cả nhóm hàng", "Uuid": "${uu_id}" }, "PrereqProductCodes": null, "MasterProductIds": null, "CategoryIds": null, "ReceivedHirenchyCategoryStr": "sản phẩm bất kỳ trong mọi nhóm hàng", "ReceivedProductIds": null, "ReceivedCategoryIds": "0", "ReceivedEntity": { "Type": 4, "conditionUuid": "${uu_id}", "CategoryIds": "0", "HasVariants": false, "ProductIds": "", "MasterProductIds": [], "ProductCodes": "", "SubCategoryIds": [], "hasVariantsMasterProductIds": [], "Id": 0, "Name": "Tất cả nhóm hàng", "Uuid": "${uu_id}" }, "ReceivedProductCodes": null } ], "StartDate": "${start_date}Z", "EndDate": "${end_date}Z", "BirthdayTimeType": 1, "LimitPromotionUsageType": 1, "RetailerId": ${retailer_id}, "InvoiceValueType": 1, "selectedBranch": [], "selectedBranchObj": [], "selectedUser": [], "selectedUserObj": [], "selectedCustomerGroup": [], "selectedCustomerGroupObj": [], "Code": "${campaign_code}", "HasTransactions": false, "IsFixedQuantity": ${is_fixed_quantity}, "CampaignBranches": [], "CampaignUsers": [], "CampainCustomerGroups": [] } }
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}