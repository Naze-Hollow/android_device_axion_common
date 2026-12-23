SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += device/axion/common/sepolicy/private
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += device/axion/common/sepolicy/public
ifeq ($(BOARD_USES_QCOM_HARDWARE),true)
BOARD_VENDOR_SEPOLICY_DIRS += device/axion/common/sepolicy/vendor/qcom

# The qcom vendor policy trees do not all define the same sysfs types (the
# legacy-um tree older SoCs use has only a few of the vendor_sysfs_* ones).
# Read what the active tree really defines and expose each as an m4 macro, so
# the shared rules only reference types that exist: checkpolicy rejects an
# allow rule whose target type is unknown.
_axion_vendor_sysfs_types := $(shell grep -rhoE --include='*.te' '^[[:space:]]*type[[:space:]]+vendor_sysfs_[A-Za-z0-9_]+' $(BOARD_VENDOR_SEPOLICY_DIRS) 2>/dev/null | awk '{print $$2}' | sort -u)
BOARD_SEPOLICY_M4DEFS += $(foreach t,battery_supply devfreq graphics kgsl kgsl_gpuclk kgsl_max_gpuclk,$(if $(filter vendor_sysfs_$(t),$(_axion_vendor_sysfs_types)),HAS_VENDOR_SYSFS_$(t)=true))

ifneq (,$(filter device/qcom/sepolicy_vndr/legacy-um/generic/vendor/common, $(BOARD_VENDOR_SEPOLICY_DIRS)))
BOARD_SEPOLICY_M4DEFS += HAS_KGSL_MAX_GPUCLK=true
endif
endif

ifneq ($(filter mt%,$(TARGET_BOARD_PLATFORM)),)
BOARD_VENDOR_SEPOLICY_DIRS += device/axion/common/sepolicy/vendor/mtk
endif
