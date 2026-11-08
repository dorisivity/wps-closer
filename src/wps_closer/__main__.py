#!/usr/bin/env python3
import sys
from pathlib import Path


if __name__ == '__main__':
    # add dependencies path
    ROOT_DIR = Path(__file__).resolve().parents[2]
    DEPENDENCIES =  ROOT_DIR.joinpath("packages")
    sys.path.insert(0, DEPENDENCIES.__str__())
    # add relative path of main.py
    PROJECT_DIR = Path(__file__).resolve().parents[1]
    sys.path.insert(1, PROJECT_DIR.__str__())
    from wps_closer.main import main
    main()
