import re

def read_tables(path):
    result={}
    for block in re.findall(r'^  cell \$fsm .*?^  end$',path.read_text(),re.M|re.S):
        par=dict(re.findall(r'^    parameter \\(\w+) (.+)$',block,re.M))
        pins=dict(re.findall(r'^    connect \\(\w+) (.+)$',block,re.M))
        name=par.pop('NAME').strip('"').lstrip('\\')
        result[name]=(par,pins)
    return result

def chunks(value,n,w):
    declared,bits=value.split("'")
    assert int(declared)==n*w==len(bits)
    return [bits[len(bits)-(i+1)*w:len(bits)-i*w] for i in range(n)]
