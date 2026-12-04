
IMAGE=git.homeserver.local/devopsfaith/docker-custom
TAG=29-cli

docker build . -t $IMAGE:$TAG
docker push $IMAGE:$TAG
