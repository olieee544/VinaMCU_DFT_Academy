from pathlib import Path
import json
p=Path('academy/curriculum/slots.js')
s=p.read_text(); prefix='window.CURRICULUM='
assert s.startswith(prefix)
d=json.loads(s[len(prefix):].strip().rstrip(';')); assert len(d)==210 and d[0]['day']==1
assert d[0]['title'] in (None,'Combinational Logic Fundamentals','Combinational Logic'), 'Review approved curriculum title before registering'
d[0].update(title='Combinational Logic Fundamentals',available=True)
p.write_text(prefix+json.dumps(d,ensure_ascii=False)+';')
p=Path('academy/framework/home.js');s=p.read_text();old="$('days').append(e)";new="if(d.available&&d.day===1){let a=document.createElement('a');a.href='lessons/week01/day01/index.html';a.textContent='Mở bài học';e.append(document.createElement('br'),a)}$('days').append(e)";assert old in s
if 'lessons/week01/day01/index.html' not in s:p.write_text(s.replace(old,new))
