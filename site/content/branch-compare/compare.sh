#!/bin/bash
set -euo pipefail
#set -x

# Get pacman and vercmp
if [[ ! -f pacman-static ]]; then
	curl "https://pkgbuild.com/~eschwartz/repo/x86_64/pacman-static-5.2.1-6-x86_64.pkg.tar.xz" | \
		bsdtar --strip-components=2 -xf - \*pacman-static \*vercmp-static
	chmod u+x pacman-static vercmp-static
fi

# Refresh package lists
declare -r mirror="https://mirror.netzspielplatz.de/manjaro/packages"

for branch in stable testing unstable; do
	mkdir -p $branch/sync
	for repo in core extra community multilib; do
		wget -qN $mirror/$branch/$repo/x86_64/$repo.db -P $branch/sync/
	done
done

if [[ -f datas.txt ]]; then
    cp datas.txt datas.work -f
fi

cat > "datas.work" << EOH
{
  "lastupdate": "$(date)",
  "data": [
EOH
declare sep=""
# Process each repo in turn
for repo in core extra community multilib; do
	mapfile -t map < <(join -a1 -a2 -e "n/a" -o auto --nocheck-order <(join -a1 -a2 -e "n/a" -o auto --nocheck-order \
		<(./pacman-static --config 'pacman.conf' -Sl -b stable "$repo" | sed "s|$repo ||" | sort) \
		<(./pacman-static --config 'pacman.conf' -Sl -b testing "$repo" | sed "s|$repo ||" | sort)) \
		<(./pacman-static --config 'pacman.conf' -Sl -b unstable "$repo" | sed "s|$repo ||" | sort))

	for package in "${map[@]}"; do
		style='0'
		IFS=$' ' read -r name stable testing unstable <<< "$package"
		[[ $(./vercmp-static "$testing"  "$stable")  -eq 1 ]] && style='1'
		[[ $(./vercmp-static "$unstable" "$testing") -eq 1 ]] && style='2'
		[[ "$testing" == "$unstable" ]] && unstable=""
		[[ "$testing" == "$stable" ]] && testing=""
		echo "${sep}[\"$name\",\"$stable\",\"$testing\",\"$unstable\",\"$repo\",$style]" >> "datas.work"
		[[ -z "$sep" ]] && sep=","
	done

done

echo -e "]\n}" >> "datas.work"

cp datas.work datas.txt -f
