*** Settings ***
Library           StringFormat
Library           Selenium2Library

*** Variables ***
${SERVER_URL}     https://autobot.kvpos.com:9009/api
${URL}            https://autobot.kvpos.com:9009
${SALE_URL}       https://autobot.kvpos.com:9009/sale/#/
${BRANCH_ID}      82660
${LatestBranch}    LatestBranch_276806_207022
${BROWSER}        chrome
${USER_NAME}      admin
${PASSWORD}       123456
