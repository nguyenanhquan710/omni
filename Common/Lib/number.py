import locale


def format_price(num):
    num_format = "{:,}".format(num)
    return num_format


def format_vnd_price(num):
    locale.setlocale(locale.LC_ALL, '')
    num_format = locale.format_string("%s", num, grouping=True)
    return num_format


def format_vnd_price(number):
    s = '%s' % number
    groups = []
    while s and s[-1].isdigit():
        groups.append(s[-3:])
        s = s[:-3]
    return s + ','.join(reversed(groups))
