#!/bin/sh

case "$*" in
  *':dump source'*)
    message='No entity named __intentional_missing__ is loaded in test workspace'
    ;;
  *)
    message='INTENTIONAL COMMAND FAILURE'
    ;;
esac

printf '%s\n' \
  '\begin{mlodyreploutput}' \
  "\\mlodyreplline{$message}" \
  '\end{mlodyreploutput}'
exit 17
