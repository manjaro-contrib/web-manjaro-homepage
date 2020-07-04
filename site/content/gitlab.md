+++
outputs = ["xphp"]
right = false
draft = false
class = "gitlab"
title = "php gitlab test form"
meta_description = "Manjaro Gitlab"
meta_keywords = "manjaro gitlab projects repositories"
weight = 3
+++

<?php
    $query=isset($_POST['q']) ? urlencode($_POST['q']) : '';
?>
<form method="POST" action="?">
    <label for="q">Search in gitlab:</label><input name="q" id="q" size="22" required type="text" placeholder="name" minlength="3" value="<?php echo $query; ?>">
</form><br>
<div class="news">
<?php
    if ( ! empty($query) ){
        $token = getenv('GITLAB_TOKEN_MANJARO') ?: 'wNbHHzWAyaJcouUPayii';
        function urlToJson($url, $debug=false) {
            $content = file_get_contents($url);
            $content = json_decode($content);
            if ($debug) { var_dump($content); }
            return $content;
        }
        //
        $url = 'https://gitlab.manjaro.org/api/v4/search?scope=projects&search='.$query.'&order_by=updated&sort=asc&per_page=45&access_token='.$token;
        foreach (urlToJson($url, false) as $item) {
            echo '<div class="card">';
            $ico = empty($item->avatar_url) ? '' : '<img src="'.$item->avatar_url.'" style="float:right;max-height:36px;">';
            echo '<h5>'.$ico.'<a href="'.$item->web_url.'" target="gitlab">'.$item->name .'</a></h5>'.
                '<div class="card-body" data-background-color="black" style="text-algn:center">'.
                    '<div class="date">'.substr($item->last_activity_at,0,10).'</div><br>'.
                    " ".$item->namespace->full_path ."".
                "</div>";
            echo "</div>";
        }
    }
?>
</div>

