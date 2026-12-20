#!/bin/bash
# From the laptop: sends the C++ sources to the Mac and tests it there
cd "$(dirname "$0")/../.."; S="source/GMCompress_gml/extensions/GMCompress/source/src source/GMCompress_gml/extensions/GMCompress/source/third_party"
tar cf - tests $S | ssh macmini 'mkdir -p ~/Github/GMCompress && cd ~/Github/GMCompress && rm -rf '$S' && tar xf -' && ssh macmini "SAN=$SAN bash ~/Github/GMCompress/tests/run.sh $*"
