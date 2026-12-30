# Unlocking ThinkPad Performance: a 23% Geekbench Gain

I gained **3,847 points—nearly 23%—in Geekbench 7 multi-core** on my ThinkPad P16 Gen 2: from 16,739 to **20,586**. The journey involved replacing the thermal interface material, applying a −50 mV BIOS offset, and tuning the fan curve. The best run was also **4.01%** above a 0 mV comparison from the same evening.

The result came with two important caveats: the CPU still reached 100 °C, and completing Geekbench does not establish long-term stability. The biggest surprise came before I could tune the voltage at all: enabling overclocking left both current limits at **1 A**, and the CPU slowed dramatically. [Restoring the original limits](#recovering-from-low-clocks) brought normal clocks back.

[Results](#geekbench-7-results) · [Advanced BIOS](#advanced-bios-via-usb) · [BIOS settings](#bios-settings) · [Fans and power](#fans-and-power) · [Thermal logs](#thermal-logs)

## The laptop and the first cooling change

The machine is a Lenovo ThinkPad P16 Gen 2, type/model `21FBS7RV00`, running CachyOS Linux x64. It has an Intel Core i9-13980HX with 8 P-cores and 16 E-cores (24 cores and 32 threads), an NVIDIA RTX 3500 Ada, and 64 GB of RAM. An earlier BIOS reading was `N3TET64W (2.00)`; I didn't confirm the version used for the final runs.

When I removed the heatsink, the stock thermal paste was a mess: the material on the CPU and its corresponding heatsink contact was spread unevenly, with a thick accumulation off to one side. The photos show what I found on both sides of the contact after separating the cooler.

![Stock thermal paste on the exposed CPU and GPU](images/stock-paste-chips.jpg)

*Before: the CPU and GPU with the original paste after the heatsink was removed.*

![Stock thermal paste left on the removed heatsink](images/stock-paste-heatsink.jpg)

*Before: the corresponding paste residue on the heatsink contact surfaces.*

I replaced it with [the PTM7950 pads I bought](https://www.amazon.ca/dp/B0CQ7F829H) on both the CPU and GPU. I haven't independently verified their authenticity.

![PTM7950 installed on the CPU and GPU before reassembly](images/ptm7950-installed.jpg)

*After: PTM7950 on the CPU and GPU before reinstalling the heatsink.*

The first CPU run after installation scored 2,761 single-core and 19,932 multi-core, compared with 2,681 and 16,739 before the change. Separately, the first post-installation CUDA score was 159,901, up from 155,177 (+3.0%). Other settings varied between runs, so these comparisons don't isolate the effect of the pads. The appearance after removing the cooler alone doesn't establish the quality of contact while it was installed.

## Geekbench 7 results

I continued with changes to the platform profile, governor, voltage offset, and fan curve. The table collects all of the Geekbench 7 CPU results, sorted by multi-core score, highest first. All runs used the same laptop and Linux x64, and PTM7950 was installed for every run except the original. Labels identify the recorded changes; unspecified settings may differ between runs.

| CPU result | Configuration | Single-core | Multi-core |
|---|---|---:|---:|
| [1201252](https://browser.geekbench.com/v7/cpu/1201252) | −50 mV, fan | 2805 | 20586 |
| [1200962](https://browser.geekbench.com/v7/cpu/1200962) | −40 mV, custom fan | 2808 | 20515 |
| [1200857](https://browser.geekbench.com/v7/cpu/1200857) | −30 mV, custom fan | 2811 | 20349 |
| [1200770](https://browser.geekbench.com/v7/cpu/1200770) | −30 mV, stock fan | 2755 | 20335 |
| [1150223](https://browser.geekbench.com/v7/cpu/1150223) | Performance governor | 2823 | 20276 |
| [1201230](https://browser.geekbench.com/v7/cpu/1201230) | −50 mV | 2806 | 20196 |
| [1200668](https://browser.geekbench.com/v7/cpu/1200668) | −20 mV | 2803 | 20027 |
| [1200525](https://browser.geekbench.com/v7/cpu/1200525) | −10 mV | 2792 | 19944 |
| [1150105](https://browser.geekbench.com/v7/cpu/1150105) | PTM7950, performance profile, powersave governor | 2761 | 19932 |
| [1200618](https://browser.geekbench.com/v7/cpu/1200618) | 0 mV, comparison run | 2792 | 19793 |
| [1150191](https://browser.geekbench.com/v7/cpu/1150191) | Balanced profile | 2005 | 18085 |
| [1200584](https://browser.geekbench.com/v7/cpu/1200584) | 0 mV, balanced profile | 2005 | 17937 |
| [1149749](https://browser.geekbench.com/v7/cpu/1149749) | Original, before PTM7950 | 2681 | 16739 |

The best multi-core run scored **2,805 single-core**, compared with 2,681 originally and 2,792 in the evening's 0 mV comparison. In the earlier −40 mV run, multi-core Clang rose from 31,199 to 32,474 against that same 0 mV run. The highest single-core score, 2,823, came earlier with the performance governor. I've settled on **−30 mV** as a balance between performance and stability, and it has been stable in my use over time.

An undervolt that's too aggressive can cause the operating system to freeze under load. After changing the offset, run an OSC stability test for 5–10 minutes as an initial check; a short test alone cannot establish stability under every workload.

## Getting into the advanced BIOS

The voltage settings I used were in the advanced BIOS menu. I followed the USB approach described below for this P16 Gen 2; firmware revisions can behave differently.

<a id="advanced-bios-via-usb"></a>

> [!WARNING]
> Formatting erases the selected drive. Choosing the wrong device can destroy your operating system and data. Firmware changes can prevent booting. Back up your data, record the original settings and current limits, and plan for firmware recovery before experimenting. Stop if you cannot identify the drive or recover the machine.

The [original ThinkPad-Forum guide](https://thinkpad-forum.de/threads/wie-man-ins-advanced-men%C3%BC-der-neueren-thinkpad-generationen-ab-plattform-t490-gelangt-undervolting.247917/) credits GamingMK and Herr Moehre. These are the reported P16 Gen 2 methods **2.1 + 2.3**. Firmware revisions can differ.

1. In Linux, identify a spare USB stick with `lsblk -o NAME,PATH,SIZE,MODEL,TRAN,MOUNTPOINTS`. Match it by model and capacity, check which device appears when connected and unmount its volumes. Confirm the target again.
2. Format the **whole USB device** as FAT32 with an empty label. The guide uses `mkfs.vfat` with `-F 32 -n "" -I` on the device itself.
3. On that same device, write one byte `0x7a` at decimal offset **10** and one byte `0xf0` at decimal offset **21**, counting from zero. The guide uses `dd` with `bs=1`, the corresponding `seek` value and `conv=notrunc`. Flush writes with `sync`.
4. Leave the prepared USB stick connected and restart. Press **F1** for setup, then promptly press **left Shift + left Ctrl** together, repeating if needed. Look for **Advanced** in setup.

## The 1 A current limit and the way back

<a id="recovering-from-low-clocks"></a>

Once I enabled overclocking, all cores slowed to about 400–800 MHz at nearly 100% load, even though the CPU was only 40–50 °C. Switching to the performance governor didn't help. Turbo requests and HWP looked normal, PL1 and PL2 both read 157 W, and `IA32_THERM_STATUS` showed `0x3000` in the low bits, consistent with electrical current limiting.

I opened **Advanced → Intel Advanced Menu → OverClocking Performance Menu → VR ICCMAX Current Override**. BIOS help gives a range of 4–2047 in quarter-amp units. Divide by four to get amps. For example, 4 means 1 A and 400 means 100 A.

| Stage | Current IA | IA override | Current GT | GT override |
|---|---:|---:|---:|---:|
| OC enabled, clocks stuck | 4 | 4 | 4 | 4 |
| OC disabled, saved and rebooted | 860 | 4 | 120 | 4 |

1. I disabled overclocking, saved, rebooted and returned to the same page.
2. I recorded the read-only **Current** fields. The overrides still showed 4. My stock IA was 860 (215 A) and GT was 120 (30 A).
3. I enabled overclocking again and set each override to its matching **stock reading**. After saving and rebooting, normal clocks returned.

The likely explanation is that enabling OC applied the minimum override to both rails. This is an inference from the readings and recovery. **Use only your own machine's verified stock limits.** Leave ICC Unlimited Mode off (roughly 512 A if enabled), and keep CEP and thermal safeguards enabled.

Under all-core stress I then saw roughly 3.3 GHz on P-cores and 2.8 GHz on E-cores at about 100 °C. The 5.6 GHz single-core turbo figure isn't an all-core target.

[valvix reported the same symptom in post #86](https://thinkpad-forum.de/threads/wie-man-ins-advanced-men%C3%BC-der-neueren-thinkpad-generationen-ab-plattform-t490-gelangt-undervolting.247917/post-2496464) and recovered with a BIOS reset. If setup is reachable, **F9** to load defaults followed by **F10** to save may help. This can reset unrelated boot settings and recovery isn't guaranteed. See also [Intel's current/EDP guidance](https://www.intel.com/content/www/us/en/support/articles/000039154/processors.html) and [processor datasheet, Table 78](https://cdrdv2-public.intel.com/743844/743844-015.pdf).

## Applying the undervolt

<a id="bios-settings"></a>

With normal clocks restored, I could experiment with the voltage offset. I applied every offset in BIOS: neither `intel-undervolt` nor `undervolt-go` could apply it from Linux, although they could read it back. A BIOS setting of −10 mV read as −9.77 mV on the core, and reverting to zero read as 0 mV. These are the settings I've settled on for now:

| Menu | Setting | Current value on this laptop |
|---|---|---|
| OverClocking Performance Menu | Overclocking | Enabled |
| Processor | Core Voltage Mode | Adaptive |
| Processor | VF Configuration Scope | All-core |
| Processor | P-core Voltage Offset | 30 |
| Processor | Offset Prefix | − |
| VR ICCMAX Current Override | IA ICC Max Override | 860 (215 A) |
| VR ICCMAX Current Override | GT ICC Max Override | 120 (30 A) |

I disabled Undervolt Protection earlier and re-enabled it for BIOS experimentation. Disabling it reduces protection against runtime voltage changes. [Intel explains the security implications and firmware dependencies](https://www.intel.com/content/www/us/en/support/articles/000094219/processors/processor-utilities-and-programs.html).

Firmware Configuration ended at **Test**, apparently the default in the [P16 Gen 2 setup dump discussed on Win-Raid](https://winraid.level1techs.com/t/request-lenovo-p16-g2-unlock-mod/98937). I would leave this setting alone.

## Tuning the fans and power profile

<a id="fans-and-power"></a>

I installed [ThinkUtils from the AUR](https://aur.archlinux.org/packages/thinkutils) ([upstream](https://github.com/vietanhdev/ThinkUtils)) and set a custom temperature curve. The screenshot shows fan levels of 0 at 40 °C, 1 at 50 °C, 3 at 60 °C, 5 at 70 °C, and 7 at approximately 77–78 °C. These are fan levels shown by ThinkUtils, not percentages; the app also displays a separate Full Speed mode.

![ThinkUtils fan curve with temperature points and fan levels](images/thinkutils-fan-curve.png)

*The custom curve in ThinkUtils, with the CPU at 52 °C and the fans at level 1 when captured.*

Verify the app starts as intended and that the fans return to firmware AUTO control if it stops.

To open ThinkUtils automatically when the graphical session starts, install the included user service from this repository:

```sh
mkdir -p ~/.config/systemd/user
cp thinkutils.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable thinkutils.service
```

It starts on the next graphical login. To start it in the current session, use `systemctl --user start thinkutils.service`; avoid starting a second instance if ThinkUtils is already open. This service launches the desktop app and does not itself configure a fan curve. Confirm the saved curve is enabled in ThinkUtils and check that it takes effect after login.

The [thinkpad_acpi driver](https://docs.kernel.org/admin-guide/laptops/thinkpad-acpi.html) needs fan control explicitly enabled. My temporary reload reset the platform profile from performance to balanced.

```sh
sudo rmmod thinkpad_acpi && sudo modprobe thinkpad_acpi fan_control=1
```

For persistence, run `./scripts/enable-thinkpad-fan-control.sh` from the repository, then reboot. The script adds the following module option without replacing existing configuration. If the driver is loaded from the initramfs, rebuild it before rebooting so it includes the new configuration.

```conf
options thinkpad_acpi fan_control=1
```

Check for `Y` on the first line of output and verify that `performance` is an available [platform profile](https://docs.kernel.org/userspace-api/sysfs-platform_profile.html).

```sh
cat /sys/module/thinkpad_acpi/parameters/fan_control
cat /sys/firmware/acpi/platform_profile_choices
cat /sys/firmware/acpi/platform_profile
```

When supported, select the profile and check the resulting settings.

```sh
echo performance | sudo tee /sys/firmware/acpi/platform_profile
cat /sys/firmware/acpi/platform_profile
cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference
cat /sys/devices/system/cpu/intel_pstate/max_perf_pct
```

I saw `performance` for the platform profile, `powersave` for the governor, `performance` for energy performance preference (EPP) and `100` for max_perf_pct. The performance governor was a separate test.

## What the thermal logs showed

<a id="thermal-logs"></a>

s-tui sampled about every two seconds. Each row covers one run including idle intervals. Average CPU usage was about 8.8–8.9% across the earlier December 29 logs. I removed the last 35 seconds from the −30 mV custom fan log for a comparable window. The two new −50 mV logs are shown by start time: their correspondence to the benchmark runs has not been independently confirmed. Dashes indicate missing summaries.

| Run after PTM7950 | Seconds | Samples | Mean °C | p90 °C | Peak °C | ≥95 °C samples | 100 °C samples |
|---|---:|---:|---:|---:|---:|---:|---:|
| Dec 21, powersave governor | — | 127 | 64.8 | — | 100 | 30 | 12 |
| Dec 21, performance governor | — | 119 | 63.8 | — | 100 | 17 | 6 |
| Dec 29, −20 mV | 236 | 116 | 70.7 | 96 | 100 | 16 | 2 |
| Dec 29, −30 mV stock fan | 238 | 117 | 70.4 | 100 | 100 | 26 | 15 |
| Dec 29, −30 mV custom fan | 238 | 117 | 70.1 | 99 | 100 | 18 | 7 |
| Dec 29, −40 mV custom fan | 234 | 115 | 68.5 | 99 | 100 | 20 | 7 |
| Dec 29, −50 mV, log 03:23:55 | 258 | 127 | 68.1 | 95 | 100 | 14 | 7 |
| Dec 29, −50 mV, log 03:29:33 | 233 | 115 | 68.7 | 99 | 100 | 23 | 11 |

| Run | Mean package W | Peak package W | Mean fans 1 / 2 RPM | Peak fans 1 / 2 RPM |
|---|---:|---:|---:|---:|
| Dec 21, powersave governor | — | — | 2586 / 2207 | — |
| Dec 21, performance governor | — | — | 2551 / 2269 | — |
| Dec 29, −20 mV | 32.8 | 137.7 | 3011 / 2743 | — |
| Dec 29, −30 mV stock fan | 32.2 | 141.4 | 3005 / 2715 | — |
| Dec 29, −30 mV custom fan | 32.7 | 147.0 | 3360 / 2921 | 4792 / 3963 |
| Dec 29, −40 mV custom fan | 33.1 | 138.8 | 3410 / 2962 | 5163 / 4322 |
| Dec 29, −50 mV, log 03:23:55 | 30.7 | 131.9 | 2666 / 2437 | 3537 / 3161 |
| Dec 29, −50 mV, log 03:29:33 | 32.8 | 133.2 | 3559 / 3059 | 5128 / 4846 |

At −30 mV the custom curve coincided with fewer 100 °C readings (7 of 117 versus 15 of 117) and faster fans. Every run still peaked at 100 °C. There was no matching 0 mV thermal log. Samples within a run are correlated, and changing fan curves and profiles makes it hard to separate their effects from voltage changes.

For my machine, the experiments produced a higher benchmark score and uncovered a current-limit setting worth checking before pursuing an undervolt. They are observations from individual runs, not a stability certification or a set of universal settings. The current limits in particular came from this laptop's own stock readings.
