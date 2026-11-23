
IMAGE=git.homeserver.local/devopsfaith/helm-custom
TAG=3.20.2-1

docker build . -t $IMAGE:$TAG
docker push $IMAGE:$TAG
