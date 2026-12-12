#!/bin/zsh
# Makes the network that plans what is behind a subject (see README.md): big-lama → Core ML at
# 512 pixels square → 8-bit weights → Bezzle/Canvas/LaMa.mlpackage, which Xcode compiles into
# the app. PYTHON names a Python that has the packages below already, to make none here.
set -euo pipefail
here=${0:A:h}
build=$here/build
mkdir -p $build
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
export UV_PYTHON_INSTALL_DIR=$build/pythons UV_CACHE_DIR=$build/uv-cache

# What was measured: this file, as it was.
url=https://huggingface.co/smartywu/big-lama/resolve/05cb2be7f8dbe6ca7c6e78f4fc827a4b2baaa4a9/big-lama.zip
sum=f1b358ca24093b93a106183b98a3dea6e8ed09f3b43ea7251eb2c81e7b4575f6

# Python 3.13, with what coremltools 9 was tested with; all of it kept in build/.
py=${PYTHON:-$build/env/bin/python}
if [[ ! -x $py ]]; then
  python3 -m venv $build/boot
  $build/boot/bin/pip install -q uv
  $build/boot/bin/uv python install 3.13
  $build/boot/bin/uv venv -q -p 3.13 $build/env
  VIRTUAL_ENV=$build/env $build/boot/bin/uv pip install -q coremltools==9.0 torch==2.7.0 numpy==2.2.6 safetensors==0.8.0 pillow==13.0.0
fi

[[ -f $build/big-lama.zip ]] || curl -fL --retry 3 -o $build/big-lama.zip $url
[[ $(shasum -a 256 $build/big-lama.zip | cut -d' ' -f1) == $sum ]] || { print -u2 "big-lama.zip is not the one measured"; exit 1; }
rm -rf $build/model
mkdir $build/model
ditto -x -k $build/big-lama.zip $build/model
$py -I $here/weights.py $build/model/big-lama/models/best.ckpt $build/generator.safetensors
$py -I $here/convert.py $build/generator.safetensors $build/LaMa.mlpackage
target=$here/../../Bezzle/Canvas/LaMa.mlpackage
rm -rf $target
mv $build/LaMa.mlpackage $target
du -sh $target
