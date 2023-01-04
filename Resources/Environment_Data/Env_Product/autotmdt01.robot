*** Variables ***
${browser}                  headlesschrome
${web_url}                  https://autotmdt01.kiotonline.shop:9921/man/#/
${retry}                    10
${retry_interval}           15s
${timeout}                  30
${max_retries}              3

#KV
${account}                  admin
${password}                 123

${shopee_auth_id}           829

${ban_hang_shopee}          https://banhang.shopee.vn/
${shopee_shop}              kiotviet_test2021
${shopee_api_endpoint}      https://partner.shopeemobile.com
${shopee_api_partner_id}    841312
${shopee_api_secret_key}    bd0008a4a86d7d076480ce55ab4a9319493ffb141f150dac5b5b16081d4a5d62
${shopee_api_shop_id}       39732564


#Lazada Shop
${lazada_api_endpoint}      https://api.lazada.vn/rest
${lazada_access_token}      50000700f32Bk5nraaagYfowgSSi7ijUhKxVGoHOmvlq1eb940eezFlxODB3chy
${lazada_app_key}           101343
${lazada_sign_method}       sha256
${lazada_secret_key}        fq3PbbVkM8dGjPTUewuTBRCWAlO1yuql
${lazada_shop}              QUẦN ÁO BABY
${lazada_api_shop_id}       200165964007
${lazada_auth_id}           830

#Tiki Shop
${tiki_api_endpoint}        https://api.tiki.vn
${tiki_bearer_token}        mcVDVLNKi3SkQBisgtM7rrFE8m0L22AOJ3_LXyMolDA.Bmwf9ipB7ak3F376xqkxjATgR08lQoywWQvNo1LlIK4
${tiki_shop}                KiotViet
${tiki_auth_id}             828
${tiki_api_shop_id}         110571
#Sendo Shop
${sendo_api_endpoint}       https://open.sendo.vn
${sendo_shop_key}           4fae271f909940dcb81c570cdbc34f56
${sendo_secret_key}         1d16c82e0ad94938ba5f31d2c49ae051
${sendo_shop}               KiotvietTest
${sendo_auth_id}            923
${sendo_api_shop_id}        852139

#Tiktok Shop
${tiktok_shop}              An95 Store
${tiktok_auth_id}           831
${tiktok_app_key}           4sse9g
${tiktok_app_secret}        cc8a4ed452ef113fb03955106e90990bd9c22247
${tiktok_app_secret}        491abd465c7fcbd353af8e077a5810db764662fd
${tiktok_bearer_token}      ROW_5zLfPAAAAAD-FkkvC3Jr9hXMshgcbe_I-IRAl5Ycw6BH-rFKn_dTHWGPWi6iIVRHI08SzD_PwbRrLdk8LAvgE1CaBBCWWMiH5zKCrxzbm2RLbLCfc-bOWA
${tiktok_api_shop_id}       7494627850020292845
${tiktok_auth_id_pos}       7494627850020292845

#Tool
${endpoint_shopee_tool}         https://shopee-tool-dev.kiotonline.shop
${endpoint_webhook_tool}        https://webhook-dev.kiotonline.shop
${endpoint_lazada_tool}         https://lzdtiki-tool-dev.kiotonline.shop
${endpoint_tiki_tool}           https://lzdtiki-tool-dev.kiotonline.shop
${endpoint_sendo_tool}          https://sendo-tool-dev.kiotonline.shop
${endpoint_tiktok_tool}         https://tiktok-tool-dev.kiotonline.shop
${endpoint_lazada_pos_tool}     https://lazada-tool-dev.kiotonline.shop
${endpoint_tiki_pos_tool}       https://tiki-tool-dev.kiotonline.shop

#Api
${XTEAM_TOOL_URL}           https://kol-xteam-internal-tools-dev.kiotonline.shop
${API_URL}                  https://api-dev.kiotonline.shop/api
${CHANNEL_API}              https://omni-channel-api-dev.kiotonline.shop
${CHANNEL_API}              https://omni-channel-api-dev.kiotonline.shop
${BRANCH_ID}                2911
${LATESTBRANCH}             LatestBranch_384313_140323
${URL}                      https://autotmdt01.kiotonline.shop:9921
${USER_ADMIN}               admin
${USER_ND}                  admin
${USER_PASSWORD}            123
${RETAILER_NAME}            autotmdt01
${SALE_API_URL}             https://autotmdt01.kiotonline.shop:9921/api
${PROMO_API}                https://kvpos.com:3209/api
${WARRANTY_API}             https://kvpos.com:53310/api
${TIMESHEET_API}            https://kvpos.com:55010

#Pos
${endpoint_kvpos_oders}     https://pos-order-service-dev.kiotonline.shop

#Facebook Pos
${fb_pos_bearertoken}       Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImtpZCI6InNCeCJ9.eyJpc3MiOiJrdnNzand0Iiwic3ViIjoxMCwiaWF0IjoxNjcyMDU0NTUzLCJleHAiOjE2NzQ2NDY1NTMsInByZWZlcnJlZF91c2VybmFtZSI6IkFkbWluIiwicm9sZXMiOlsiVXNlciJdLCJrdnVzZXRmYSI6MCwia3Z3YWl0b3RwIjowLCJrdnNlcyI6Ijg3ODMwYTE1MzE5OTQxM2NiNzA1ZWJmYjQ5MmU3YWU5Iiwia3Z1aWQiOjEwLCJrdmxhbmciOiJ2aS1WTiIsImt2dXR5cGUiOjAsImt2dWxpbWl0IjoiRmFsc2UiLCJrdnVhZG1pbiI6IlRydWUiLCJrdnVhY3QiOiJUcnVlIiwia3Z1bGltaXR0cmFucyI6IkZhbHNlIiwia3Z1c2hvd3N1bSI6IlRydWUiLCJrdmJpZCI6OSwia3ZyaW5kaWQiOjEsImt2cmNvZGUiOiJhbm50MjIiLCJrdnJpZCI6NjYzMDc5LCJrdnVyaWQiOjY2MzA3OSwia3ZyZ2lkIjoxLCJwZXJtcyI6IiJ9.do4i3_92mNMW8bSiuQXLSMegh4hOGPgT81AfJCgI4lHAlxV0wb7DrXEYLfe_WI--Uy76tUzZeeDQBWFKRCkEFgX_log781onhBQbyGCON-bujyvhfQyRGHB12mI3wD7WJLx5Gy8xZaynQSsEa3RU2Yeaaht3Wttn-HN9b8O82qz4E8GuuapNFHwRITApZnNVd0mZQNApAhCkvhtIm-YRkAau12xrLIto_Xi7RGkJwyca8UhcmIF-c2nEGMBqE2yX46PDiHiSAUjXndQhDC_GvRmH543ys1pcoQVOLfuxa9fJ1Mod91eX9LUHK3H3UOhF0wtWNty769vvlw84eMElhQ
${fb_extended_token}        EAAGINEDhQzIBALBoc2K8CINANFjymI36nrsXMnjdOzl0f72LhWSFpfDwI796fSaMCYUsJkCnReFJzfIXn6JDKsKSmj9lCU5JrLRBBNyDnPOsh4V1Ksubdb5OZBtuqZCCFMc3I52m8cfoDHGwXtPGSCTul7zDkdyy7JqnTZAbetvr7Qo0bTp
${fb_pos_retailer_id}       663079
${fb_pos_api_endpoint}      https://fb-websocket-api-dev.kiotonline.shop
#Mobile
${Retailer}                 autotmdt01
${retailer_id}              667198
${Endpoint_mobile}          https://pos-order-service-dev.kiotonline.shop
${API_URL_MOBILE}           https://mobile-api-dev.kiotonline.shop
