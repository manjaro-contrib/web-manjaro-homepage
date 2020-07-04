.PHONY = help test server docker setup clean
.DEFAULT_GOAL = help

DSTATE = "$(shell systemctl is-active docker)"

help:
	@echo "---------------------HELP-----------------------"
	@echo -e "make server\t Generate project files"
	@echo -e "make test \t Test the project in hugo server"
	@echo -e "make setup \t Run cron compare-branches"
	@echo -e "make clean \t Remove compare-branches pacman datas"
	@echo -e "make docker \t Run static project with nginx"
	@echo "------------------------------------------------"

test:
	@echo ":: test url: http://localhost:1313/"
	@cd site/; \
	hugo server -wDEFv --disableFastRender --noHTTPCache

server:
	@cd site/; \
	hugo

#docker: setup
docker: dockerservice
	@cd site/; \
	hugo
	@echo -e "\nrun: ' docker-compose -f  docker/docker-compose.yml down ' after exit\n"; \
	echo ":: test url: http://localhost/\n"
	@cd docker/; \
	docker-compose up; # -d ??
	@echo -e "\nrun: ' docker-compose -f  docker/docker-compose.yml down ' after exit\n"; \

dockerservice:
	@echo "docker: $(DSTATE)"
	if [[ $(DSTATE) != "active" ]]; then \
		sudo systemctl start docker; \
	fi

all:
	@echo
	
setup:
	@echo "compare-branches: generate json datas..."
	@cd site/content/branch-compare/; \
	bash ./compare.sh; \
	bash ./compare.sh arm; 

clean:
	@cd site/content/branch-compare/; \
	rm -rf arm; \
	rm -rf x86_64; 
