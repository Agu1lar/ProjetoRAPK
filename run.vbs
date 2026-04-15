Set objShell = CreateObject("WScript.Shell")
Set objExec = objShell.Exec("cmd /c python C:\Users\User\Downloads\ProjetoRAPK-main\inline_analysis.py")
Do While Not objExec.Status
  WScript.Sleep 100
Loop
WScript.Echo objExec.StdOut.ReadAll()
WScript.Echo objExec.StdErr.ReadAll()
