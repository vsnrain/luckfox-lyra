#!/bin/sh

PWM=/sys/class/pwm/pwmchip0
DUTY="${1:-50}"

# Validate 0..100
case "$DUTY" in
    ''|*[!0-9]*)
        echo "Usage: $0 <0-100>"
        exit 1
        ;;
esac

if [ "$DUTY" -gt 100 ]; then
    echo "Duty cycle must be 0..100"
    exit 1
fi

# Export only if pwm0 doesn't already exist
if [ ! -d "$PWM/pwm0" ]; then
    echo 0 > "$PWM/export"
fi

PERIOD=10000
DUTY_NS=$((PERIOD * DUTY / 100))

echo "$PERIOD"  > "$PWM/pwm0/period"
echo "$DUTY_NS" > "$PWM/pwm0/duty_cycle"
echo 1          > "$PWM/pwm0/enable"

