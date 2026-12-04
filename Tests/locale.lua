local A={}
GetLocale=function() return 'enUS' end
assert(loadfile('Locale.lua'))('CampfireDice',A)
assert(A.L('Runde erstellen')=='Create game')
assert(A.L('unknown')=='unknown')
GetLocale=function() return 'deDE' end
assert(loadfile('Locale.lua'))('CampfireDice',A)
assert(A.L('Runde erstellen')=='Runde erstellen')
print('Locale checks passed')
