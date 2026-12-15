#! /bin/bash

API_TARGET_DIR=../mc-config-tool-doc/source/_static

function make_javadoc () {
	mvn -DskipTests=true clean compile javadoc:javadoc javadoc:aggregate
	cp -rf target/site/apidocs/ $API_TARGET_DIR
	#mkdir -p mc-config-site/apidocs/resources/fonts/
	#touch mc-config-site/apidocs/resources/fonts/dejavu.css
}

make_javadoc
#make -C sourcedoc clean html github
#git -C mc-config-site status
#git -C mc-config-site commit -a -m "update apidocs on `date +%Y-%m-%dT%H:%M:%S%z`"


