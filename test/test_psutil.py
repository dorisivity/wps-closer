import psutil

for proc in psutil.process_iter():
    print(f" name is {proc.name()} , pid is {proc.pid}, status is {proc.status()}")
