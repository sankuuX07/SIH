import sys
import json
import os

def read_file(path):
    with open(path, 'r', encoding='utf-8') as f:
        print(f.read())

def write_file(path, content):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Written to {path}")

def replace_in_file(path, old, new):
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    content = content.replace(old, new)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Replaced in {path}")

if __name__ == "__main__":
    action = sys.argv[1]
    path = sys.argv[2]
    if action == 'read':
        read_file(path)
    elif action == 'replace':
        replace_in_file(path, sys.argv[3], sys.argv[4])
    elif action == 'write':
        write_file(path, sys.argv[3])
