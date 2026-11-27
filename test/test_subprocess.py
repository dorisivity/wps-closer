import subprocess

run_ret =subprocess.run("/usr/bin/flatpak list | cut -f1",shell=True , capture_output=True)

res = run_ret.stdout.strip()
l = list(res.decode("UTF-8").splitlines())

print(l)
