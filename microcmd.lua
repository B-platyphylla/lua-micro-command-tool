--[=[
比上一版（1.0版）减少了一些函数，现在是真正的microcmd了;
添加了对参数的支持;
删去了可能很少用的函数，只保留解析功能;
花三个小时重写所有函数.
Compared to the previous version (1.0), some functions have been reduced, making it a true microcmd. Support for parameters has been added;
rarely used functions have been removed, keeping only the parsing functionality; 
all functions were rewritten over three hours.
]=]
microcmd={}
local _--不污染全局虚变量
microcmd._VERSION='2.0.0 beta'
function microcmd:splitStr(str)
  local result = {}
  local sbs
  local isq=false
  local l={}
  for i=1,#str do   --说明；这里先保留引号，后续会去除引号
    sbs=string.sub(str,i,i)
    if sbs:find"%s" and not isq then--有空格且不在引号内
      if #l >=1 then
        result[#result+1]=table.concat(l);l={}--保存
      end
    elseif (sbs=="'" or sbs=='"')  then--出现引号
      if isq and isq==sbs then--代表引号结束
        isq=false
        l[#l+1]=sbs --保存引号
        --result[#result+1]=table.concat(l);l={}--这里注不注释结果都差不多，需要可以自行取消注释
      elseif not isq and (i==1 or string.sub(str,i-1,i-1):find"%s") then--还没有引上，上一个必须是空格
        isq=sbs
        l[#l+1]=sbs
      else
        l[#l+1]=sbs
      end
    else
      l[#l+1]=sbs
    end
  end
  if #l >=1 then
    result[#result+1]=table.concat(l);l={}--如果不以空格结尾，肯定会有一个没保存的
  end
  return result
end

function microcmd:midprocess(form)
  local flags={}
  local result={}
  for i=1,#form do
    local word = form[i]
    if word and word:find("^%-.+")and not (form[i+1] and form[i+1]:find("^%-.")) then --带参数
      local para={}
      for j=i+1,#form do
        if not form[j]:find("^%-.") then
          para[#para+1]=form[j]
          form[j]=nil--或者替换为空格
        else break end
      end
      flags[word:match([[%-+(.+)]])]=para
    elseif word and word:find("^%-.+") then
      flags[word:match([[%-+(.+)]])]=true
    elseif word and word:find([[^(["']).+%1$]]) then--去引号
      _,result[#result+1]=word:match([[^(["'])(.+)%1?$]])
    elseif word and #word>=1 then
      result[#result+1]=word
    end
    form[i]=form[i] or false
  end
  return result,flags
end
microcmd.commandFunctionTable={}
function microcmd:findFunction (path,flags)
  local funcout
  local value={}
  local f = self.commandFunctionTable
  local vs=#path+1
  if #path==0 then
    return false,'no input'
  end
  
  if not f then 
    return false,'no function table'
  end
  for i=1,#path do--迭代求函数
    f=f[path[i]]
    if not f then
      return false,'no function'
    elseif type(f) =="function" then
      funcout=f
      vs=i
      break
    elseif type(f) ~="table" then
      return false,tostring(f)..' from '..tostring(i)..' is not a function'
    end
  end
  for i=vs+1,#path do---求实参
    if path[i]=="false" then
      value[#value+1]=false
    elseif path[i]=="true" then
      value[#value+1]=true
    elseif tonumber(path[i]) then
      value[#value+1]=tonumber(path[i])
    else
      value[#value+1]=path[i]
    end
  end
  if not funcout then return false,'not find function' end
  return funcout,value,flags
end

function microcmd:analyse(command)--please use it
  local path,flag=self:midprocess(self:splitStr(command))
  return self:findFunction(path,flag)
end
  return microcmd