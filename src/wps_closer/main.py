from typing import cast
from Xlib import display,X, error
from Xlib.protocol.rq import Event
from Xlib.xobject.drawable import Window
from Xlib import Xatom
import subprocess
import signal
import sys
import logging

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s",  datefmt="%Y-%m-%d %H:%M:%S", stream=sys.stderr)


WPS_WM_NAME = "WPS Office"
WPS_WM_CLASS = "wpsoffice"
WPS_RUNNING = False
current = set()  # a set of clients name
flatpak_killing_cmd = "flatpak kill cn.wps.wps_365"

# Connect to the X server
dpy = display.Display()
screen = dpy.screen()
NET_CLIENT_LIST = dpy.intern_atom("_NET_CLIENT_LIST")
root_window = cast(Window, screen.root)
root_window.change_attributes(event_mask = (X.PropertyChangeMask | X.StructureNotifyMask | X.SubstructureNotifyMask))

def handle_event(ev: Event):
    try:
        global WPS_WM_CLASS
        global WPS_RUNNING
        global current
        win = cast(Window, ev.window)

        # When the wps window is minimized or closed, it will be Unmap but not Destory the window
        if ev.type is X.UnmapNotify:
            clients = root_window.get_full_property(property=NET_CLIENT_LIST,property_type=X.AnyPropertyType)
            if clients is not None:
                current.clear()
                for window_id in clients.value:
                    win = dpy.create_resource_object("window", window_id)
                    wm_class = cast(tuple[str, str],win.get_wm_class())
                    _, x11_client_class_name = wm_class
                    if x11_client_class_name.__eq__(WPS_WM_CLASS):
                        WPS_RUNNING = True

                    current.add(x11_client_class_name)

            if WPS_RUNNING is True:
                still_running = None
                # for each the class set of clients name
                for x11_client_class_name in current:
                    if x11_client_class_name.__eq__(WPS_WM_CLASS):
                        still_running = True
                        logging.debug(f"Windows Unmap: {x11_client_class_name} is still running...")
                        break
                    else:
                        still_running = False

                if still_running is False:
                    logging.info("WPS windows was closed, prepare to kill WPSOffice...")
                    logging.info(f"Executing: {flatpak_killing_cmd}")
                    subprocess.run(flatpak_killing_cmd.split(' '), check=True)
                    WPS_RUNNING = False
                    still_running = None
                    logging.info("WPS has been killed")

        elif ev.type is X.CreateNotify:
            clients = root_window.get_full_property(property=NET_CLIENT_LIST,property_type=X.AnyPropertyType)
            if clients is not None:
                current.clear()
                for window_id in clients.value:
                    win = dpy.create_resource_object("window", window_id)
                    wm_class = cast(tuple[str, str],win.get_wm_class())
                    _, x11_client_class_name = wm_class
                    if x11_client_class_name.__eq__(WPS_WM_CLASS):
                        WPS_RUNNING = True

                    current.add(x11_client_class_name)

    except error.BadWindow:
        pass

def signal_handler(signum, frame):
    logging.info("Received interrupt signal")
    sys.exit(0)

def run():
    global dpy
    while True:
        event = dpy.next_event()
        handle_event(event)

def main():
    signal.signal(signal.SIGINT, signal_handler)
    try:
        run()
    except Exception as e:
        logging.error(f"Exception: {e}")
        sys.exit(1)
    finally:
        logging.info("Closing X11 Connect...")
        dpy.close()
        logging.info("Exited")
