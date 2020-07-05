.PHONY = help test server docker setup news clean
.DEFAULT_GOAL = help

DSTATE = "$(shell systemctl is-active docker)"

help:
	@echo "---------------------HELP-----------------------"
	@echo -e "make server\t Generate project files in docs/"
	@echo -e "make test \t Test the project in hugo server"
	@echo -e "make setup \t Run cron compare-branches and news"
	@echo -e "make news \t Generate static news"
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
	echo -e ":: test url: http://localhost/\n"
	@cd docker/; \
	docker-compose up; # -d ??

dockerservice:
	@echo "docker: $(DSTATE)"
	if [[ $(DSTATE) != "active" ]]; then \
		sudo systemctl start docker; \
	fi

all:
	@echo
	
setup: news
	@echo "compare-branches: generate json datas..."
	@cd site/content/branch-compare/; \
	bash ./compare.sh; \
	bash ./compare.sh arm;

news:
	python site/content/news/gen.py # gen fake news for best referer

clean:
	@cd site/content/branch-compare/; \
	rm -rf arm; \
	rm -rf x86_64; 
