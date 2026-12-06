import PySpin

system = PySpin.System.GetInstance()
cam_list = system.GetCameras()
cam = cam_list.GetByIndex(0)

cam.Init()
nodemap = cam.GetNodeMap()
# Désactiver le NUC automatique
#nm = cam.nodemap

node_NUC_mode = PySpin.CEnumerationPtr(nodemap.GetNode("NUCMode"))

if(node_NUC_mode.GetIntValue() == 0):
    print("NUC_mode is already deactivated")

else:
    node_NUC_mode_off = node_NUC_mode.GetEntryByName("Off")
    node_NUC_mode.SetIntValue(node_NUC_mode_off.GetValue())
    print("NUC_mode successfully deactivated !")

cam.DeInit()
cam_list.Clear()
#system.ReleaseInstance()
