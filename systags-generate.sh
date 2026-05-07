#!/usr/bin/env sh

uctags -R \
  --c-kinds=+p --fields=+iaS --extras=+q \
  -f ~/systags \
  /usr/include /usr/local/include

