#!/bin/bash

function TIMESTAMP {
  echo "[$(date +'%F %H:%M:%S')] "
}

BASE_DIR=$(dirname "$0")
if [ -z "$BASE_DIR" ] || [ "$0" = "bash" ]; then
    >&2 echo "error: variable 'BASE_DIR' is not defined";
    return 1;
fi
BASE_DIR=$(readlink -e "$BASE_DIR")
if [ ! -d "$BASE_DIR" ]; then
    >&2 echo "error: path 'BASE_DIR' is not a valid directory";
    return 1;
fi
LOG_DIR=${BASE_DIR}/logs
cd ${BASE_DIR}

rm -rf ${LOG_DIR}
mkdir -p ${LOG_DIR}

TOOLS=${BASE_DIR}/../../../tools
TABLE_CONFIG=${BASE_DIR}/../tables
INDEX_CONFIG=${BASE_DIR}/../indexes
DATA_DIR=${BASE_DIR}/../data-k8s-nginx

# Variables that define a scope of the ingest
DATABASE=dp2
DATABASE_OPT="--database=${DATABASE}"
ALL_REPLICAS_OPT="--all-replicas"
VERBOSE_OPT="--verbose"
DEBUG_OPT="--debug"
DIRECTOR_TABLES="Object Source DiaObject ShearObject DiaSourceOnSSObject IsolatedStarStellarMotions"
PARTITIONED_TABLES="Object Source ForcedSource DiaObject DiaSource DiaSourceOnDiaObject DiaSourceOnSSObject ForcedSourceOnDiaObject ShearObject IsolatedStarStellarMotions"
FULLY_REPLICATED_TABLES="SSObject SSSource Visit VisitDetector CoaddPatches mpc_orbits current_identifications numbered_identifications"
ALL_TABLES="${PARTITIONED_TABLES} ${FULLY_REPLICATED_TABLES}"

# Table parameters
SSObject_TABLE_PARAMS="--charset=utf8mb4 --collation=utf8mb4_uca1400_ai_ci"
mpc_orbits_TABLE_PARAMS="--charset=utf8mb4 --collation=utf8mb4_uca1400_ai_ci"

# CSV dialect definitions for the tables
Object_CSV_DIALECT=
Source_CSV_DIALECT=
ForcedSource_CSV_DIALECT=
DiaObject_CSV_DIALECT=
DiaSource_CSV_DIALECT=
DiaSourceOnDiaObject_CSV_DIALECT=
DiaSourceOnSSObject_CSV_DIALECT=
ForcedSourceOnDiaObject_CSV_DIALECT=
ShearObject_CSV_DIALECT=
SSObject_CSV_DIALECT='--fields-enclosed-by="'
SSSource_CSV_DIALECT='--fields-enclosed-by="'
Visit_CSV_DIALECT='--fields-enclosed-by="'
VisitDetector_CSV_DIALECT='--fields-enclosed-by="'
IsolatedStarStellarMotions_CSV_DIALECT=
CoaddPatches_CSV_DIALECT='--fields-enclosed-by=" --fields-terminated-by=,'
mpc_orbits_CSV_DIALECT="--fields-enclosed-by=' --fields-terminated-by=,"
current_identifications_CSV_DIALECT="--fields-enclosed-by=' --fields-terminated-by=,"
numbered_identifications_CSV_DIALECT="--fields-enclosed-by=' --fields-terminated-by=,"

#APP=register-database
#LOG=${LOG_DIR}/${APP}.log
#echo $(TIMESTAMP)"Register database ${DATABASE} -> ${LOG}"
#${TOOLS}/${APP}.py ${DATABASE_OPT} ${VERBOSE_OPT} ${DEBUG_OPT} ../${DATABASE}.json >& ${LOG}
#if [ $? -ne 0 ] ; then
#  echo $(TIMESTAMP)FAILED;
#  exit 1;
#fi

APP=set-ingest-config
LOG=${LOG_DIR}/${APP}.log
echo $(TIMESTAMP)"Configuring ingest parameters for database ${DATABASE} -> ${LOG}"
${TOOLS}/${APP}.py ${DATABASE_OPT} ${VERBOSE_OPT} ${DEBUG_OPT} ./${DATABASE}.config.json >& ${LOG}
if [ $? -ne 0 ] ; then
  echo $(TIMESTAMP)FAILED;
  exit 1;
fi

