@rem dt: library; public: .dt.iso .dt.iso.end .dt.jdn .dt.civil .dt.now .dt.ctime .dt.ctime.w .dt.ctime.m .dt.span
@for %%L in (:.dt.iso :.dt.iso.end :.dt.jdn :.dt.civil :.dt.now :.dt.ctime :.dt.ctime.w :.dt.ctime.m :.dt.span) do @if "%~1" == "%%L" (@shift /1&@goto %%L)
@goto dt

@rem dt(): N in env:ERRORLEVEL
@rem   dateLibraryNotACommand()
:dt
@echo %~n0: date helpers for banix commands; embed with bapp>&2
@set "ERRORLEVEL=2"&@goto .std.err.out

@rem dt.iso(localDate): S in env:.dt.iso
@rem   localShortDateToIsoDate(localDate)
:.dt
  :.dt.iso
@set ".dt.iso="&@set ".dt.p=dd/MM/yyyy"&@set ".dt.v="&@set ".dt.c="
@for /f "tokens=1,2" %%A in ("%~1") do @set ".dt.v=%%A"&@set ".dt.c=%%B"
@set ".dt.t=#%.dt.v%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @if "%.dt.t:~1,1%" == "%%C" @set ".dt.c="
  @if defined .dt.c (@set ".dt.v=%.dt.c%")
@for /f "tokens=1,2*" %%A in ('@call "%WinDir%\System32\reg.exe" query "HKCU\Control Panel\International" /v sShortDate 2^>NUL') do @if /i "%%A" == "sShortDate" @set ".dt.p=%%C"
@for %%T in (yyyy yy y) do @call set ".dt.p=%%.dt.p:%%T=Y%%"
@for %%T in (MM M) do @call set ".dt.p=%%.dt.p:%%T=M%%"
@for %%T in (dd d) do @call set ".dt.p=%%.dt.p:%%T=D%%"
@for %%T in (/ . - ",") do @call set ".dt.p=%%.dt.p:%%~T=%%"
@set ".dt.p=%.dt.p: =%"
@for %%V in (D M Y) do @set ".dt.o.%%V="
@for /f "tokens=1-3 delims=/.-, " %%A in ("%.dt.v%") do @call set ".dt.o.%.dt.p:~0,1%=%%A"&@call set ".dt.o.%.dt.p:~1,1%=%%B"&@call set ".dt.o.%.dt.p:~2,1%=%%C"
  @if NOT defined .dt.o.Y (@goto .dt.iso.end)
  @if NOT defined .dt.o.D (@goto .dt.iso.end)
  @if NOT defined .dt.o.M (@goto .dt.iso.end)
  @if "%.dt.o.M:~1%" == "" (@set ".dt.o.M=0%.dt.o.M%")
  @if "%.dt.o.D:~1%" == "" (@set ".dt.o.D=0%.dt.o.D%")
  @if "%.dt.o.Y:~2%" == "" (@set ".dt.o.Y=20%.dt.o.Y%")
@set ".dt.iso=%.dt.o.Y%-%.dt.o.M%-%.dt.o.D%"
  :.dt.iso.end
@for %%V in (D M Y) do @set ".dt.o.%%V="
@set ".dt.p="&@set ".dt.v="&@set ".dt.c="&@set ".dt.t="
@goto :eof

@rem dt.jdn(isoDate): N in env:.dt.n
@rem   julianDayNumber(isoDate)
:.dt.jdn
@set ".dt.n="
@for /f "tokens=1-3 delims=-" %%A in ("%~1") do @set /a ".dt.y=1%%A-10000"&@set /a ".dt.m=1%%B-100"&@set /a ".dt.d=1%%C-100"
  @if NOT defined .dt.d (@goto :eof)
@set /a ".dt.a=(14-%.dt.m%)/12"
@set /a ".dt.y=%.dt.y%+4800-%.dt.a%"
@set /a ".dt.m=%.dt.m%+12*%.dt.a%-3"
@set /a ".dt.n=%.dt.d%+(153*%.dt.m%+2)/5+365*%.dt.y%+%.dt.y%/4-%.dt.y%/100+%.dt.y%/400-32045"
@for %%V in (y m d a) do @set ".dt.%%V="
@goto :eof

@rem dt.civil(jdn): S in env:.dt.iso .dt.y .dt.m .dt.d .dt.wd
@rem   isoDateAndWeekdayOfJulianDay(jdn)
:.dt.civil
@set /a ".dt.a=%~1+32044"
@set /a ".dt.b=(4*%.dt.a%+3)/146097"
@set /a ".dt.c=%.dt.a%-146097*%.dt.b%/4"
@set /a ".dt.e=(4*%.dt.c%+3)/1461"
@set /a ".dt.f=%.dt.c%-1461*%.dt.e%/4"
@set /a ".dt.g=(5*%.dt.f%+2)/153"
@set /a ".dt.d=%.dt.f%-(153*%.dt.g%+2)/5+1"
@set /a ".dt.m=%.dt.g%+3-12*(%.dt.g%/10)"
@set /a ".dt.y=100*%.dt.b%+%.dt.e%-4800+%.dt.g%/10"
@set /a ".dt.wd=(%~1+1)%%7"
@set ".dt.m=0%.dt.m%"&@set ".dt.d=0%.dt.d%"
@set ".dt.m=%.dt.m:~-2%"&@set ".dt.d=%.dt.d:~-2%"
@set ".dt.iso=%.dt.y%-%.dt.m%-%.dt.d%"
@for %%V in (a b c e f g) do @set ".dt.%%V="
@goto :eof

@rem dt.now(): N in env:.dt.n .dt.s .dt.cs  S in env:.dt.iso .dt.hms
@rem   currentJulianDaySecondsAndCentiseconds()
:.dt.now
@set ".dt.tm=%time: =0%"&@set ".dt.dd=%date%"
@call :.dt.iso "%.dt.dd%"
@call :.dt.jdn "%.dt.iso%"
@for /f "tokens=1-4 delims=:.," %%A in ("%.dt.tm%") do @set /a ".dt.s=(1%%A-100)*3600+(1%%B-100)*60+(1%%C-100)"&@set /a ".dt.cs=1%%D-100"&@set ".dt.hms=%%A:%%B:%%C"
@set ".dt.tm="&@set ".dt.dd="&@set ".dt.t="
@goto :eof

@rem dt.ctime(jdn, hms): S in env:.dt.ctime
@rem   ctimeStyleTimestamp(jdn, hoursMinutesSeconds)
:.dt.ctime
@call :.dt.civil %~1
@set ".dt.k=0"
@for %%W in (Sun Mon Tue Wed Thu Fri Sat) do @call :.dt.ctime.w %%W
@set ".dt.k=0"
@for %%M in (Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec) do @call :.dt.ctime.m %%M
@set ".dt.ctime=%.dt.wn% %.dt.mn% %.dt.d% %~2 %.dt.y%"
@set ".dt.k="&@set ".dt.wn="&@set ".dt.mn="
@goto :eof
  :.dt.ctime.w
  @if "%.dt.k%" == "%.dt.wd%" (@set ".dt.wn=%~1")
@set /a ".dt.k+=1"
@goto :eof
  :.dt.ctime.m
@set /a ".dt.k+=1"
@set ".dt.t=0%.dt.k%"
  @if "%.dt.t:~-2%" == "%.dt.m%" (@set ".dt.mn=%~1")
@set ".dt.t="
@goto :eof

@rem dt.span(seconds): S in env:.dt.span
@rem   daysHoursMinutesSecondsOfDuration(seconds)
:.dt.span
@set /a ".dt.sd=%~1/86400"
@set /a ".dt.sh=%~1/3600%%24"
@set /a ".dt.sm=%~1/60%%60"
@set /a ".dt.ss=%~1%%60"
@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
