#!/usr/bin/env python

import os
import sys
import urllib.request
import html
import re
from xml.etree import ElementTree as ET
import datetime

max_jours = 30  # linit history


class DataNew:

    def __init__(self, title: str, href: str, pubdate: str, text: str, category: str):
        self.title = title
        self.text = html.unescape(text)
        self.link = href
        self.category = category
        self.pubdate = datetime.datetime.strptime(pubdate, '%a, %d %b %Y %H:%M:%S %z').date()

    def remove_html_tags(self, text):
        """Remove html tags from a string"""
        clean = re.compile('<.*?>')
        return re.sub(clean, '', text).lstrip().replace("\n", " ").replace("\t", ' ').replace('"', '')

    def __str__(self):
        return \
            f"\n{self.title}\t" \
            f"\n{self.link}\t" \
            f"{self.pubdate.strftime('%d/%m/%Y')} ({self.days} days)"  \
            f"\n{self.remove_html_tags(self.text)[0:255]}\n"

    def to_yaml(self):
        return \
            "- new:\n" \
            f"    title: \"{self.title}\"\n" \
            f"    href: \"{self.link}\"\n" \
            f"    desc: \"{self.remove_html_tags(self.text)[0:255]}\"\n" \
            f"    tag: {self.category}\n\n"

    @property
    def days(self):
        delta = datetime.datetime.today().date() - self.pubdate
        return delta.days

for arg in sys.argv[1:]:
    try:
        max_jours = int(arg)
    except ValueError:
        pass

try:
    with urllib.request.urlopen('https://forum.manjaro.org/c/announcements.rss') as f_url:
        datas = f_url.read()
except urllib.error.HTTPError:
    exit(1)

root = ET.fromstring(datas)
news = []
for t in root.findall("channel/item"):
    new = DataNew(
        title=t.find('title').text,
        href=t.find('link').text,
        pubdate=t.find('pubDate').text,
        category=t.find('category').text,
        text=t.find('description').text
    )
    if new.days > max_jours:
        break
    news.append(new)

#if "-n" not in sys.argv[1:]:
#   news.sort(key=lambda x: x.pubdate)
for new in news:
    print(new)

with open(os.path.dirname(__file__) + "/../../data/news/all.yaml", "w") as f_out:
    for new in news:
        f_out.write(new.to_yaml())
