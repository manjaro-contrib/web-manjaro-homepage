+++
outputs = ["xphp"]
right = false
draft = false
class = "branch"
title = "php test"
meta_description = "Manjaro News"
meta_keywords = "manjaro news"
weight = 3
+++

one test , we run php ...
<ul class="news">
<?php
    //var_dump($_SERVER);
    // best way is include file.php as ...
    // require_once($_SERVER["DOCUMENT_ROOT"].'/../php/config.php'); require_once($_SERVER["DOCUMENT_ROOT"].'/../php/actu.php');
    // echo 'root: '.$_SERVER["DOCUMENT_ROOT"];
    $url='https://forum.manjaro.org/c/announcements/stable-updates.rss';
    $content = file_get_contents($url);
    $x = new SimpleXmlElement( $content, LIBXML_NOCDATA, false );
    foreach($x->channel->item as $entry) {
        echo '<li class="card"><a href="'.$entry->link.'" target="forum"><strong>'.$entry->title.'</strong></a><div class="card-body" data-background-color="black">';
        echo '<div class="date">'.substr($entry->pubDate, 5, -15).'</div>';
        $content = strip_tags($entry->description->__tostring());
        echo '<p><i>'.substr($content, 0, 220).'</i></p>';
        echo '</div></li>';
    }
?>
</ul>
end php !
