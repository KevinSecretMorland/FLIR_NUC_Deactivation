# FLIR thermal camera calibration with MATLAB and PySpin

This project relates the mean gray level in a selected region of a plate to the plate temperature measured with a thermometer. MATLAB captures the images. Before the first capture, it runs a Python script to disable automatic non-uniformity correction (NUC).

## Why disable automatic NUC before calibration?

Infrared sensor pixels respond slightly differently to the same signal. NUC compensates for some of these differences. If the camera applies a correction between captures, the gray level in the same region can change even when the plate temperature stays constant. Disabling automatic NUC avoids this source of variation, although fixed-pattern noise may become more visible.

## Set up the camera and software

1. Connect one GigE Vision-compatible FLIR camera and close any applications using it. The Python script selects the first camera it detects, and the MATLAB script expects a single camera IP address.
2. Install the Spinnaker SDK and its Python interface, PySpin, for a Python environment compatible with MATLAB. MATLAB also needs GigE Vision support and the region selection functions from Image Processing Toolbox.
3. In `sensor_flir.m`, update the Windows path passed to `pyenv` so it points to the Python executable for that environment. Place both scripts in the current MATLAB folder.

## Collect ten calibration measurements

Run `sensor_flir` in MATLAB. The script terminates any previous Python session, configures Python to run in `OutOfProcess` mode, and calls `Deactivate.py`. PySpin initializes the camera, reads the GenICam `NUCMode` node, and selects `Off` if the current value is nonzero. It then deinitializes the camera and clears the device list. The explicit call to `ReleaseInstance()` is commented out.

The Python script assumes that zero means `Off`. Check that this mapping applies to your camera model and that the node is present and writable. The procedure also assumes that the camera retains this setting after PySpin closes it and MATLAB reopens it.

MATLAB opens the camera in `Mono16` format. Repeat the following steps for each reference temperature.

1. Enter the thermometer reading in °C when prompted. MATLAB then captures an image.
2. Draw a rectangle over the plate in the displayed image. Select the same physical region at each temperature so the measurements are comparable.
3. MATLAB displays the mean gray level within the rectangle, pairs it with the temperature you entered, and saves the full image as `calib_T<temperature>.png`. Entering the same temperature twice produces the same filename and overwrites the earlier image.

## Read the calibration curve

The plot shows mean gray level **G** on the horizontal axis and reference temperature **T** in °C on the vertical axis. Each point represents one of the ten measurements. The dashed red line shows the least-squares fit **T = a × G + b**. MATLAB stores the slope **a** in `p(1)` and the intercept **b** in `p(2)`. The measured values remain in the workspace vectors `grayLevel` and `temperature`.

The explanation of NUC and the handover from PySpin to MATLAB is based on *Rôle de Deactivate.py dans l’acquisition FLIR* (August 16, 2026, sections 1–4.1).
